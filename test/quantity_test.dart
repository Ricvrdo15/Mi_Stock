import 'package:flutter_test/flutter_test.dart';
import 'package:mi_stock/core/quantity.dart';
import 'package:mi_stock/models/inventory.dart';
void main(){
  test('Acceso exacto sin distinguir mayúsculas',(){expect(authorized('Mariana'),isTrue);expect(authorized('MARIANA'),isTrue);expect(authorized('Marian'),isFalse);expect(authorized(' Mariana'),isFalse);expect(authorized(''),isFalse);});
  test('Decimales exactos',(){expect(parseQuantity('2,125'),2125);expect(parseQuantity('0.1'),100);expect(parseQuantity('0'),0);expect(parseQuantity('-2'),isNull);expect(parseQuantity('1,0001'),isNull);expect(quantity(2125),'2,125');expect(quantity(1000),'1');});
  test('Alerta de stock bajo incluye igualdad',(){const p=Product(id:1,name:'Queso',category:'Quesos',stock:1000,minimum:1000,unit:'kg',notes:'');expect(p.low,isTrue);});
}
