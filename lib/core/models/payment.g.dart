// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PaymentAdapter extends TypeAdapter<Payment> {
  @override
  final int typeId = 5;

  @override
  Payment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Payment(
      id: fields[0] as String,
      invoiceId: fields[1] as String,
      amount: fields[2] as double,
      method: fields[3] as PaymentMethod,
      transactionId: fields[4] as String?,
      notes: fields[5] as String?,
      paymentDate: fields[6] as DateTime,
      createdAt: fields[7] as DateTime,
      stripePaymentId: fields[8] as String?,
      paypalPaymentId: fields[9] as String?,
      bankReference: fields[10] as String?,
      receiptNumber: fields[11] as String?,
      isReconciled: fields[12] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Payment obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.invoiceId)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.method)
      ..writeByte(4)
      ..write(obj.transactionId)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.paymentDate)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.stripePaymentId)
      ..writeByte(9)
      ..write(obj.paypalPaymentId)
      ..writeByte(10)
      ..write(obj.bankReference)
      ..writeByte(11)
      ..write(obj.receiptNumber)
      ..writeByte(12)
      ..write(obj.isReconciled);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PaymentMethodAdapter extends TypeAdapter<PaymentMethod> {
  @override
  final int typeId = 6;

  @override
  PaymentMethod read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PaymentMethod.cash;
      case 1:
        return PaymentMethod.cashOnDelivery;
      case 2:
        return PaymentMethod.creditCard;
      case 3:
        return PaymentMethod.bankTransfer;
      case 4:
        return PaymentMethod.stripe;
      case 5:
        return PaymentMethod.paypal;
      case 6:
        return PaymentMethod.other;
      default:
        return PaymentMethod.cash;
    }
  }

  @override
  void write(BinaryWriter writer, PaymentMethod obj) {
    switch (obj) {
      case PaymentMethod.cash:
        writer.writeByte(0);
        break;
      case PaymentMethod.cashOnDelivery:
        writer.writeByte(1);
        break;
      case PaymentMethod.creditCard:
        writer.writeByte(2);
        break;
      case PaymentMethod.bankTransfer:
        writer.writeByte(3);
        break;
      case PaymentMethod.stripe:
        writer.writeByte(4);
        break;
      case PaymentMethod.paypal:
        writer.writeByte(5);
        break;
      case PaymentMethod.other:
        writer.writeByte(6);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentMethodAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
