import 'package:floor/floor.dart';

@Entity(tableName: 'lastupdate', primaryKeys: ['id'])
class LastUpdate {
  int ? id;
  String ? lastUpdate;
  LastUpdate({
    this.id,
    this.lastUpdate
  });
}