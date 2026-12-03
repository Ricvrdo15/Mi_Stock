import 'package:material_ui/material_ui.dart';
import '../core/quantity.dart';
import '../data/inventory_db.dart';
import '../models/inventory.dart';

class MovementDialog extends StatefulWidget {
  final Product product; final bool incoming;
  const MovementDialog({super.key,required this.product,required this.incoming});
  @override State<MovementDialog> createState()=>_MovementDialogState();
}
class _MovementDialogState extends State<MovementDialog> {
  final amount=TextEditingController();
  bool saving=false; String? error;
  @override void dispose(){amount.dispose();super.dispose();}
  Future<void> save() async {
    if(saving)return; final n=parseQuantity(amount.text);
    if(n==null||n==0){setState(()=>error='Ingresa una cantidad mayor a cero (máx. 3 decimales).');return;}
    setState((){saving=true;error=null;});
    try {await InventoryDb.instance.move(widget.product.id,widget.incoming,n);if(mounted)Navigator.pop(context,true);}
    catch(e){if(mounted)setState((){saving=false;error=e is FormatException?e.message:'No se pudo registrar el movimiento.';});}
  }
  @override Widget build(BuildContext context){final p=widget.product; final n=parseQuantity(amount.text);final next=n==null?null:p.stock+(widget.incoming?n:-n);
    return PopScope(canPop:!saving,child:AlertDialog(title:Text(widget.incoming?'Registrar entrada':'Registrar salida'),content:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(p.name,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18)),const SizedBox(height:4),Text(p.supplier),Text('Disponible: ${quantity(p.stock)} ${p.unit}'),const SizedBox(height:16),
      TextField(controller:amount,enabled:!saving,autofocus:true,keyboardType:const TextInputType.numberWithOptions(decimal:true),onChanged:(_)=>setState(()=>error=null),onSubmitted:(_)=>save(),decoration:InputDecoration(labelText:'Cantidad',suffixText:p.unit,errorText:error,errorMaxLines:3)),
      if(next!=null&&next>=0)...[const SizedBox(height:12),Text('Stock resultante: ${quantity(next)} ${p.unit}')],
    ]),actions:[TextButton(onPressed:saving?null:()=>Navigator.pop(context),child:const Text('Cancelar')),FilledButton(onPressed:saving?null:save,child:Text(saving?'Guardando…':'Confirmar'))]));
  }
}
