import 'package:material_ui/material_ui.dart';
import '../core/quantity.dart';
import '../data/inventory_db.dart';
import '../data/catalog.dart';
import '../models/inventory.dart';

class ProductForm extends StatefulWidget {
  final Product? product;
  final String? initialSupplier;
  final List<String> suppliers;
  const ProductForm({super.key,this.product,this.initialSupplier,this.suppliers=initialSuppliers});
  @override State<ProductForm> createState()=>_ProductFormState();
}
class _ProductFormState extends State<ProductForm> {
  final form=GlobalKey<FormState>();
  late final TextEditingController name, initial, minimum, notes, supplier;
  late String category, unit;
  bool saving=false;
  bool unitEditable=false;
  @override void initState(){super.initState();final p=widget.product;name=TextEditingController(text:p?.name??'');initial=TextEditingController(text:quantity(p?.stock??0));minimum=TextEditingController(text:quantity(p?.minimum??0));notes=TextEditingController(text:p?.notes??'');category=p?.category??categories.first;unit=p?.unit??units.first;supplier=TextEditingController(text:p?.supplier??widget.initialSupplier??'');unitEditable=p==null;if(p!=null){InventoryDb.instance.canChangeUnit(p).then((allowed){if(mounted)setState(()=>unitEditable=allowed);}).catchError((Object _){});}} 
  @override void dispose(){name.dispose();initial.dispose();minimum.dispose();notes.dispose();supplier.dispose();super.dispose();}
  String? validateNumber(String? v)=>parseQuantity(v??'')==null?'Usa un número positivo o cero, hasta 3 decimales.':null;
  Future<void> save() async {
    if(saving||!form.currentState!.validate())return;
    setState(()=>saving=true);
    try { await InventoryDb.instance.save(id:widget.product?.id,name:name.text,category:category,unit:unit,initial:parseQuantity(initial.text)!,minimum:parseQuantity(minimum.text)!,notes:notes.text,supplier:supplier.text);if(mounted)Navigator.pop(context,true); }
    catch(e){if(mounted){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e is FormatException?e.message:'No se pudo guardar el producto. Inténtalo de nuevo.')));setState(()=>saving=false);}}
  }
  @override Widget build(BuildContext context)=>PopScope(canPop:!saving,child:Scaffold(appBar:AppBar(title:Text(widget.product==null?'Nuevo producto':'Editar producto')),body:SafeArea(child:Form(key:form,child:ListView(padding:const EdgeInsets.all(20),children:[
    TextFormField(controller:name,enabled:!saving,maxLength:100,textCapitalization:TextCapitalization.sentences,decoration:const InputDecoration(labelText:'Nombre del producto',prefixIcon:Icon(Icons.label_outline)),validator:(v)=>(v??'').trim().isEmpty?'Escribe el nombre.':null),
    const SizedBox(height:12),TextFormField(controller:supplier,enabled:!saving,maxLength:80,textCapitalization:TextCapitalization.words,decoration:const InputDecoration(labelText:'Proveedor o grupo',prefixIcon:Icon(Icons.local_shipping_outlined),helperText:'Elige uno de abajo o escribe otro.')),
    Wrap(spacing:6,runSpacing:4,children:widget.suppliers.map((s)=>ActionChip(label:Text(s),onPressed:saving?null:()=>setState(()=>supplier.text=s))).toList()),
    const SizedBox(height:12),DropdownButtonFormField<String>(initialValue:category,decoration:const InputDecoration(labelText:'Categoría'),items:categories.map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(),onChanged:saving?null:(v)=>setState(()=>category=v!)),
    const SizedBox(height:16),DropdownButtonFormField<String>(initialValue:unit,decoration:const InputDecoration(labelText:'Unidad'),items:units.map((u)=>DropdownMenuItem(value:u,child:Text(u=='kg'?'Kilogramos (kg)':'Unidades'))).toList(),onChanged:saving||!unitEditable?null:(v)=>setState(()=>unit=v!)),
    if(widget.product==null)...[const SizedBox(height:16),TextFormField(controller:initial,enabled:!saving,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:'Stock inicial',suffixText:unit),validator:validateNumber)],
    const SizedBox(height:16),TextFormField(controller:minimum,enabled:!saving,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:'Stock mínimo',suffixText:unit,helperText:'Se avisará cuando el stock llegue a este valor.'),validator:validateNumber),
    const SizedBox(height:16),TextFormField(controller:notes,enabled:!saving,maxLength:500,maxLines:3,decoration:const InputDecoration(labelText:'Notas (opcional)',alignLabelWithHint:true)),
    const SizedBox(height:18),FilledButton.icon(onPressed:saving?null:save,icon:const Icon(Icons.check),label:Text(saving?'Guardando…':'Guardar producto')),
  ])))));
}
