import 'package:track_master/models/devices/pivot_model.dart';

/// Represents a single entry in the `sensors` array of the GPSWOX response.
class DeviceSensorModel {
  final int? id;
  final int? userId;
  final String? hashId;
  final int? deviceId;
  final String? name;
  final String? type;
  final String? tag;
  final String? formula;
  final String? unit;
  final double? minValue;
  final double? maxValue;
  final int? showInPopup;
  final int? showInReport;
  final String? textValue;
  final String? fullName;
  final int? setHighAlarm;
  final int? setLowAlarm;
  final double? highAlarm;
  final double? lowAlarm;
  final String? valueFormula;
  final PivotModel? pivot;
  final String? value;
  final dynamic val;

  const DeviceSensorModel({
    this.id,
    this.userId,
    this.hashId,
    this.deviceId,
    this.name,
    this.type,
    this.tag,
    this.formula,
    this.unit,
    this.minValue,
    this.maxValue,
    this.showInPopup,
    this.showInReport,
    this.textValue,
    this.fullName,
    this.setHighAlarm,
    this.setLowAlarm,
    this.highAlarm,
    this.lowAlarm,
    this.valueFormula,
    this.pivot,
    this.value,
    this.val,
  });

  factory DeviceSensorModel.fromMap(Map<String, dynamic> map) {
    return DeviceSensorModel(
      id: _parseInt(map['id']),
      userId: _parseInt(map['user_id']),
      hashId: map['hash_id']?.toString(),
      deviceId: _parseInt(map['device_id']),
      name: map['name']?.toString(),
      type: map['type']?.toString(),
      tag: map['tag']?.toString(),
      formula: map['formula']?.toString(),
      unit: map['unit']?.toString(),
      minValue: _parseDouble(map['min_value']),
      maxValue: _parseDouble(map['max_value']),
      showInPopup: _parseInt(map['show_in_popup']),
      showInReport: _parseInt(map['show_in_report']),
      textValue: map['text_value']?.toString(),
      fullName: map['full_name']?.toString(),
      setHighAlarm: _parseInt(map['set_high_alarm']),
      setLowAlarm: _parseInt(map['set_low_alarm']),
      highAlarm: _parseDouble(map['high_alarm']),
      lowAlarm: _parseDouble(map['low_alarm']),
      valueFormula: map['value_formula']?.toString(),
      pivot: map['pivot'] is Map
          ? PivotModel.fromMap(
              (map['pivot'] as Map).cast<String, dynamic>(),
            )
          : null,
      value: map['value']?.toString(),
      val: map['val'],
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'hash_id': hashId,
      'device_id': deviceId,
      'name': name,
      'type': type,
      'tag': tag,
      'formula': formula,
      'unit': unit,
      'min_value': minValue,
      'max_value': maxValue,
      'show_in_popup': showInPopup,
      'show_in_report': showInReport,
      'text_value': textValue,
      'full_name': fullName,
      'set_high_alarm': setHighAlarm,
      'set_low_alarm': setLowAlarm,
      'high_alarm': highAlarm,
      'low_alarm': lowAlarm,
      'value_formula': valueFormula,
      'pivot': pivot?.toMap(),
      'value': value,
      'val': val,
    };
  }

  DeviceSensorModel copyWith({
    int? id,
    int? userId,
    String? hashId,
    int? deviceId,
    String? name,
    String? type,
    String? tag,
    String? formula,
    String? unit,
    double? minValue,
    double? maxValue,
    int? showInPopup,
    int? showInReport,
    String? textValue,
    String? fullName,
    int? setHighAlarm,
    int? setLowAlarm,
    double? highAlarm,
    double? lowAlarm,
    String? valueFormula,
    PivotModel? pivot,
    String? value,
    dynamic val,
  }) {
    return DeviceSensorModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      hashId: hashId ?? this.hashId,
      deviceId: deviceId ?? this.deviceId,
      name: name ?? this.name,
      type: type ?? this.type,
      tag: tag ?? this.tag,
      formula: formula ?? this.formula,
      unit: unit ?? this.unit,
      minValue: minValue ?? this.minValue,
      maxValue: maxValue ?? this.maxValue,
      showInPopup: showInPopup ?? this.showInPopup,
      showInReport: showInReport ?? this.showInReport,
      textValue: textValue ?? this.textValue,
      fullName: fullName ?? this.fullName,
      setHighAlarm: setHighAlarm ?? this.setHighAlarm,
      setLowAlarm: setLowAlarm ?? this.setLowAlarm,
      highAlarm: highAlarm ?? this.highAlarm,
      lowAlarm: lowAlarm ?? this.lowAlarm,
      valueFormula: valueFormula ?? this.valueFormula,
      pivot: pivot ?? this.pivot,
      value: value ?? this.value,
      val: val ?? this.val,
    );
  }

  static int? _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double? _parseDouble(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
