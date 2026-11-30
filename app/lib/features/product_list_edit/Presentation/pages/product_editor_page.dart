import 'dart:async';
import 'dart:io';

import 'package:app/core/utils/barcode_code39.dart';
import 'package:app/core/utils/numbers.dart';
import 'package:app/features/product_list_edit/Data/local/product_draft_store.dart';
import 'package:app/features/product_list_edit/Domain/entities/inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/entities/product.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_category.dart';
import 'package:app/features/product_list_edit/Domain/entities/product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_image_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/add_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/delete_product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_a_product.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/get_product_image.dart';
import 'package:app/features/product_list_edit/Domain/usecase/update_inventory_item.dart';
import 'package:app/features/product_list_edit/Domain/usecase/update_product.dart';
import 'package:app/features/product_list_edit/Presentation/bloc/bloc/product_bloc.dart';
import 'package:app/features/product_list_edit/Presentation/widgets/barcode_labels.dart';
import 'package:app/features/product_list_edit/Presentation/widgets/variant_matrix.dart';
import 'package:app/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

/// Replaces the old add/edit dialogs.
///
/// Why a page: the dialogs were recreated on every loading state (losing
/// half-entered variants) and could not fit a size × color matrix on a tablet.
/// This page keeps all input in one state object, autosaves a draft, and only
/// talks to the server when the shopkeeper presses save.
class ProductEditorPage extends StatefulWidget {
  const ProductEditorPage({
    super.key,
    required this.categories,
    this.productName,
    this.productSlug,
  });

  final List<ProductCategoryEntity> categories;
  final String? productName;

  /// Slug is unique; prefer it when the product list already knows it.
  final String? productSlug;

  @override
  State<ProductEditorPage> createState() => _ProductEditorPageState();
}

class _ProductEditorPageState extends State<ProductEditorPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final VariantMatrixController _variants = VariantMatrixController();

  ProductEntity? _product;
  int? _productId;
  String? _createdSlug;
  String? _createdPublished;
  int? _selectedCategory;
  String _status = 'p';
  File? _mainImage;
  List<ProductImageEntity> _gallery = [];
  Set<int> _initialVariantIds = {};

  bool _loading = true;
  bool _saving = false;
  bool _galleryBusy = false;
  String? _loadError;

  Timer? _draftTimer;
  bool _suppressDraft = false;
  bool _saved = false;
  bool _draftRestored = false;
  DateTime? _draftSavedAt;

  bool get _isNew => widget.productName == null;

  static const Map<String, String> _statusChoices = {
    'p': 'نمایش در سایت',
    'd': 'عدم نمایش در سایت',
  };

  @override
  void initState() {
    super.initState();
    _name.addListener(_scheduleDraftSave);
    _description.addListener(_scheduleDraftSave);
    _variants.addListener(_scheduleDraftSave);

    if (_isNew) {
      _selectedCategory = _firstCategoryId;
      _loading = false;
      _restoreDraft();
    } else {
      _loadProduct();
    }
  }

  int? get _firstCategoryId {
    for (final category in _flattenCategories(widget.categories)) {
      if (category.id != null) return category.id;
    }
    return null;
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    _name.dispose();
    _description.dispose();
    _variants.removeListener(_scheduleDraftSave);
    _variants.dispose();
    super.dispose();
  }

  List<ProductCategoryEntity> _flattenCategories(
    List<ProductCategoryEntity> source,
  ) {
    final result = <ProductCategoryEntity>[];
    void walk(List<ProductCategoryEntity> items) {
      for (final item in items) {
        result.add(item);
        final children = item.children;
        if (children != null && children.isNotEmpty) {
          walk(children.cast<ProductCategoryEntity>());
        }
      }
    }

    walk(source);
    return result;
  }

  Future<void> _loadProduct() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final product = await sl<GetAProductUseCase>()(
        params: widget.productSlug ?? widget.productName,
      );
      final id = product.id;
      if (id == null) throw Exception('شناسه محصول دریافت نشد');

      List<InventoryItemEntity> items = [];
      List<ProductImageEntity> images = [];
      try {
        items = await sl<GetProductItemInvetoryUseCase>()(params: id);
      } catch (_) {
        // A product without variants is valid; keep editing it.
      }
      try {
        images = await sl<GetProductImageUseCase>()(params: id);
      } catch (_) {
        // Gallery is optional.
      }

      if (!mounted) return;
      _suppressDraft = true;
      _product = product;
      _productId = id;
      _name.text = product.name ?? '';
      _description.text = product.description ?? '';
      _selectedCategory = product.category ?? _firstCategoryId;
      _status = product.status ?? 'p';
      _gallery = images;
      _variants.loadExisting(items);
      _initialVariantIds =
          items.map((item) => item.id).whereType<int>().toSet();
      _loading = false;
      _suppressDraft = false;
      setState(() {});

      await _restoreDraft();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'دریافت محصول ناموفق بود.\n$error';
      });
    }
  }

  // ---------------------------------------------------------------- drafts

  void _scheduleDraftSave() {
    if (_suppressDraft || _saved || _loading) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 400), _persistDraft);
  }

  Map<String, dynamic> _draftJson() => {
        'product_id': _productId,
        'slug': _createdSlug ?? _product?.slug,
        'published': _createdPublished ?? _product?.published,
        'name': _name.text,
        'description': _description.text,
        'category': _selectedCategory,
        'status': _status,
        'image': _mainImage?.path,
        'variants': _variants.toJson(),
      };

  Future<void> _persistDraft() async {
    if (_saved || _suppressDraft) return;
    try {
      await ProductDraftStore.save(_productId, _draftJson());
    } catch (_) {
      // Never break editing because a draft could not be written.
    }
  }

  Future<void> _restoreDraft() async {
    final draft = await ProductDraftStore.load(_productId);
    if (!mounted || draft == null) return;

    _suppressDraft = true;
    try {
      // If a previous session created the product but failed while saving its
      // variants, adopt that product id instead of creating a duplicate.
      final draftProductId = (draft['product_id'] as num?)?.toInt();
      if (_productId == null && draftProductId != null) {
        _productId = draftProductId;
        _createdSlug = draft['slug']?.toString();
        _createdPublished = draft['published']?.toString();
      }
      final name = (draft['name'] ?? '').toString();
      final description = (draft['description'] ?? '').toString();
      if (name.isNotEmpty) _name.text = name;
      if (description.isNotEmpty || _description.text.isEmpty) {
        _description.text = description;
      }
      final category = (draft['category'] as num?)?.toInt();
      if (category != null) _selectedCategory = category;
      final status = draft['status']?.toString();
      if (status != null && status.isNotEmpty) _status = status;

      final imagePath = draft['image']?.toString();
      if (imagePath != null &&
          imagePath.isNotEmpty &&
          File(imagePath).existsSync()) {
        _mainImage = File(imagePath);
      }

      final variants = draft['variants'];
      if (variants is Map) {
        _variants.restore(Map<String, dynamic>.from(variants));
      }

      final savedAt = DateTime.tryParse((draft['saved_at'] ?? '').toString());
      _draftRestored = true;
      _draftSavedAt = savedAt;
    } catch (_) {
      // A corrupt draft is ignored; the server data stays untouched.
    } finally {
      _suppressDraft = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _discardDraft() async {
    _draftTimer?.cancel();
    await ProductDraftStore.clear(_productId);
    await ProductDraftStore.clear(null);
    if (!mounted) return;
    setState(() {
      _draftRestored = false;
      _draftSavedAt = null;
    });
  }

  // ---------------------------------------------------------------- images

  Future<void> _pickMainImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (picked == null || !mounted) return;
      setState(() => _mainImage = File(picked.path));
      _scheduleDraftSave();
    } catch (_) {
      _showMessage('انتخاب عکس ناموفق بود');
    }
  }

  Future<void> _addGalleryImage() async {
    if (_productId == null || _galleryBusy) return;
    File? file;
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (picked == null) return;
      file = File(picked.path);
    } catch (_) {
      _showMessage('انتخاب عکس ناموفق بود');
      return;
    }

    if (!mounted) return;
    setState(() => _galleryBusy = true);
    try {
      await sl<AddProductImageUseCase>()(
        params: ProductImageEntity(
          id: null,
          imageurl: file.path,
          productid: _productId,
        ),
      );
      await _reloadGallery();
      _showMessage('عکس به گالری اضافه شد');
    } catch (error) {
      _showMessage('افزودن عکس ناموفق بود: $error');
    } finally {
      if (mounted) setState(() => _galleryBusy = false);
    }
  }

  Future<void> _deleteGalleryImage(ProductImageEntity image) async {
    if (_galleryBusy || image.id == null) return;
    setState(() => _galleryBusy = true);
    try {
      await sl<DeleteProductImageUseCase>()(params: image.id!);
      await _reloadGallery();
      _showMessage('عکس حذف شد');
    } catch (error) {
      _showMessage('حذف عکس ناموفق بود: $error');
    } finally {
      if (mounted) setState(() => _galleryBusy = false);
    }
  }

  Future<void> _reloadGallery() async {
    if (_productId == null) return;
    final images = await sl<GetProductImageUseCase>()(params: _productId!);
    if (mounted) setState(() => _gallery = images);
  }

  // ------------------------------------------------------------------ save

  String _newSlug() {
    final stamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    return 'p$stamp';
  }

  Future<bool> _validateVariants() async {
    if (_variants.rows.isNotEmpty) {
      final seen = <String>{};
      for (final row in _variants.rows) {
        if (row.size.trim().isEmpty) {
          _showError('برای همه ردیف‌ها سایز را وارد کنید.');
          return false;
        }
        if (row.quantity < 0 || row.price < 0 || row.rawPrice < 0) {
          _showError('موجودی و قیمت نمی‌توانند منفی باشند.');
          return false;
        }
        if (row.barcode.trim().isEmpty) {
          row.barcode = Code39.generateUnique(seen);
        }
        if (!seen.add(row.barcode)) {
          row.barcode = Code39.generateUnique(seen);
          seen.add(row.barcode);
        }
      }
      return true;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('بدون رنگ و سایز'),
        content: const Text(
          'این محصول هیچ رنگ/سایزی ندارد و در صفحه فروش قابل استفاده نخواهد بود. '
          'با این حال ذخیره شود؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('برگرد'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ذخیره بدون موجودی'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_name.text.trim().isEmpty) {
      _showError('نام محصول را وارد کنید.');
      return;
    }
    if (!await _validateVariants() || !mounted) return;

    setState(() => _saving = true);
    _draftTimer?.cancel();

    final progress = ValueNotifier<String>('در حال ذخیره مشخصات محصول...');
    _showProgressDialog(progress);
    final failures = <String>[];
    var saved = false;

    try {
      final product = _product;
      // After a partially successful save the product already exists; retrying
      // must update it instead of creating a duplicate.
      final creating = _productId == null;
      final slug = product?.slug ?? _createdSlug ?? _newSlug();
      final published = product?.published ??
          _createdPublished ??
          DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
      final entity = ProductEntity(
        id: _productId,
        name: _name.text.trim(),
        description: _description.text.trim(),
        image: _mainImage?.path,
        published: published,
        status: _status,
        slug: slug,
        category: _selectedCategory ?? product?.category,
        all_parents: product?.all_parents,
      );

      if (creating) {
        final created = await sl<AddProductUseCase>()(params: entity);
        var productId = created?.id;
        if (productId == null) {
          productId = await _resolveCreatedProductId(slug);
        }
        if (productId == null) {
          throw Exception(
            'محصول ساخته شد ولی شناسه آن دریافت نشد؛ رنگ/سایزها ذخیره نشدند.',
          );
        }
        _productId = productId;
        _createdSlug = slug;
        _createdPublished = published;
        // Recovery draft now belongs to the real product id.
        await ProductDraftStore.clear(null);
        await _persistDraft();
      } else {
        await sl<UpdateProductUseCase>()(params: entity);
      }

      final productId = _productId!;
      final currentIds =
          _variants.rows.map((row) => row.id).whereType<int>().toSet();
      final deletedIds = _initialVariantIds.difference(currentIds);

      for (final id in deletedIds) {
        progress.value = 'حذف رنگ/سایز حذف‌شده...';
        try {
          await sl<DeleteInventoryItemUseCase>()(params: id);
        } catch (error) {
          failures.add('حذف موجودی #$id: $error');
        }
      }

      var index = 0;
      for (final row in _variants.rows) {
        index++;
        final label = [
          if (row.color.trim().isNotEmpty) row.color,
          if (row.size.trim().isNotEmpty) row.size,
        ].join(' / ');
        progress.value =
            'ذخیره ${label.isEmpty ? 'ردیف' : label} ($index/${_variants.rows.length})';
        final item = row.toEntity(productId);
        try {
          if (row.id == null) {
            final createdItem =
                await sl<AddInventoryItemUseCase>()(params: item);
            final createdId = createdItem?.id;
            if (createdId != null) {
              row.id = createdId;
              _initialVariantIds.add(createdId);
            }
          } else {
            await sl<UpdateInventoryItemUseCase>()(params: item);
          }
        } catch (error) {
          failures.add('${label.isEmpty ? 'ردیف $index' : label}: $error');
        }
      }

      if (failures.isNotEmpty) {
        throw Exception(failures.take(6).join('\n'));
      }

      _saved = true;
      await ProductDraftStore.clear(_productId);
      await ProductDraftStore.clear(null);
      sl<ProductBloc>().add(const GetProducts("", ""));
      saved = true;
    } catch (error) {
      failures.add(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        Navigator.of(context).pop(); // close progress dialog
        // Not disposed here: the dialog's exit animation can still read the
        // notifier for a frame. It is a tiny object and gets collected.
        setState(() => _saving = false);
      }
    }

    if (saved && mounted) {
      _showMessage('محصول و ${_variants.rows.length} ترکیب ذخیره شد.');
      Navigator.of(context).pop(true);
      return;
    }

    if (failures.isNotEmpty && mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('ذخیره کامل نشد'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Text(
                '${failures.join('\n')}\n\n'
                'پیش‌نویس شما حفظ شده است؛ اتصال را بررسی کنید و دوباره ذخیره بزنید.',
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('باشه'),
            ),
          ],
        ),
      );
    }
  }

  Future<int?> _resolveCreatedProductId(String slug) async {
    try {
      final product = await sl<GetAProductUseCase>()(params: slug);
      if (product.id != null) return product.id;
    } catch (_) {
      // Try the name as a fallback for servers keyed by subject.
    }
    try {
      final product = await sl<GetAProductUseCase>()(params: _name.text.trim());
      return product.id;
    } catch (_) {
      return null;
    }
  }

  void _showProgressDialog(ValueNotifier<String> progress) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ValueListenableBuilder<String>(
                valueListenable: progress,
                builder: (_, value, __) =>
                    Text(value, style: const TextStyle(fontSize: 13)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------- labels

  void _openBarcodeLabels() {
    final labels = _labelData();
    if (labels.isEmpty) {
      _showError('اول رنگ/سایز بسازید تا بارکد داشته باشید.');
      return;
    }
    showBarcodeLabelsDialog(context, labels: labels);
  }

  List<BarcodeLabelData> _labelData() {
    final name = _name.text.trim().isEmpty ? 'محصول' : _name.text.trim();
    return _variants.rows
        .where((row) => row.barcode.isNotEmpty)
        .map(
          (row) => BarcodeLabelData(
            title: name,
            subtitle: [
              if (row.color.trim().isNotEmpty) row.color,
              if (row.size.trim().isNotEmpty) row.size,
              '${formatMoney(row.price)} تومان',
            ].join(' / '),
            code: row.barcode,
          ),
        )
        .toList();
  }

  // ------------------------------------------------------------------ ui

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('توجه'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('باشه'),
          ),
        ],
      ),
    );
  }

  Future<void> _leave() async {
    _draftTimer?.cancel();
    if (!_saved) {
      await _persistDraft();
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: AppBar(
        backgroundColor: Colors.blue[300],
        title: Text(_isNew ? 'افزودن محصول' : 'ویرایش محصول'),
        actions: [
          IconButton(
            tooltip: 'چاپ برچسب بارکد',
            onPressed: _openBarcodeLabels,
            icon: const Icon(Icons.print_outlined),
          ),
          TextButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save, color: Colors.white),
            label: const Text('ذخیره', style: TextStyle(color: Colors.white)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? _buildError()
              : _buildBody(),
      bottomNavigationBar: _loading
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_variants.rows.length} ترکیب • موجودی کل ${_variants.totalStock}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.teal,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _saving ? null : _leave,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('بازگشت (پیش‌نویس می‌ماند)'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(_saving ? 'در حال ذخیره...' : 'ذخیره محصول'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Card(
        margin: const EdgeInsets.all(24),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.orange),
              const SizedBox(height: 12),
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('بازگشت'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _loadProduct,
                    child: const Text('تلاش دوباره'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 1000;

    final details = _buildDetailsCard();
    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VariantMatrixEditor(controller: _variants),
        if (_productId != null) _buildGalleryCard(),
      ],
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_draftRestored) _buildDraftBanner(),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: details),
                const SizedBox(width: 16),
                Expanded(flex: 3, child: right),
              ],
            )
          else ...[
            details,
            right,
          ],
        ],
      ),
    );
  }

  Widget _buildDraftBanner() {
    final time =
        _draftSavedAt == null ? '' : DateFormat('HH:mm').format(_draftSavedAt!);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Row(
        children: [
          const Icon(Icons.restore, color: Colors.orange, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'کار ذخیره‌نشده قبلی بازیابی شد${time.isEmpty ? '' : ' (آخرین ذخیره $time)'}. '
              'با «ذخیره محصول» نهایی می‌شود.',
              style: const TextStyle(fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: _discardDraft,
            child: const Text(
              'حذف پیش‌نویس',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard() {
    final categories = _flattenCategories(widget.categories)
        .where((category) => category.id != null)
        .toList();
    final categoryIds = categories.map((category) => category.id!).toSet();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'مشخصات محصول',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildMainImage(),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'نام محصول *',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: categoryIds.contains(_selectedCategory)
                  ? _selectedCategory
                  : null,
              decoration: const InputDecoration(
                labelText: 'دسته‌بندی',
                border: OutlineInputBorder(),
              ),
              items: categories
                  .map(
                    (category) => DropdownMenuItem<int>(
                      value: category.id,
                      child: Text(
                        category.name ?? '',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() => _selectedCategory = value);
                _scheduleDraftSave();
              },
              hint: const Text('انتخاب دسته‌بندی'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _statusChoices.containsKey(_status) ? _status : 'p',
              decoration: const InputDecoration(
                labelText: 'نمایش در سایت',
                border: OutlineInputBorder(),
              ),
              items: _statusChoices.entries
                  .map(
                    (entry) => DropdownMenuItem<String>(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() => _status = value ?? 'p');
                _scheduleDraftSave();
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _description,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'توضیحات',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            if (_productId != null) ...[
              const SizedBox(height: 12),
              Text(
                'شناسه محصول: $_productId',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMainImage() {
    final product = _product;
    Widget image;
    if (_mainImage != null) {
      image = Image.file(_mainImage!, fit: BoxFit.cover);
    } else if (product?.image != null && product!.image!.isNotEmpty) {
      image = Image.network(
        '${sl<ConfigService>().baseUrl}/${product.image}',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imagePlaceholder(),
      );
    } else {
      image = _imagePlaceholder();
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(width: 110, height: 110, child: image),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'عکس اصلی محصول',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Text(
                'برای جست‌وجوی راحت‌تر در سایت و گزارش‌ها',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickMainImage,
                    icon: const Icon(Icons.image_outlined, size: 18),
                    label: const Text('انتخاب عکس'),
                  ),
                  if (_mainImage != null)
                    TextButton(
                      onPressed: () => setState(() => _mainImage = null),
                      child: const Text('حذف انتخاب'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: Colors.grey.shade100,
      alignment: Alignment.center,
      child: const Icon(Icons.checkroom, size: 40, color: Colors.grey),
    );
  }

  Widget _buildGalleryCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'گالری عکس‌ها',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                if (_galleryBusy)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                OutlinedButton.icon(
                  onPressed: _galleryBusy ? null : _addGalleryImage,
                  icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                  label: const Text('افزودن عکس'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_gallery.isEmpty)
              const Text(
                'هنوز عکسی در گالری نیست.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _gallery
                    .map(
                      (image) => Stack(
                        clipBehavior: Clip.none,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              image.imageurl ?? '',
                              width: 90,
                              height: 90,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 90,
                                height: 90,
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.broken_image),
                              ),
                            ),
                          ),
                          Positioned(
                            top: -6,
                            left: -6,
                            child: IconButton(
                              tooltip: 'حذف عکس',
                              visualDensity: VisualDensity.compact,
                              onPressed: _galleryBusy
                                  ? null
                                  : () => _deleteGalleryImage(image),
                              icon: const Icon(
                                Icons.cancel,
                                color: Colors.redAccent,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}
