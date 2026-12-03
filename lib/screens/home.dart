import 'package:material_ui/material_ui.dart';
import '../core/quantity.dart';
import '../data/inventory_db.dart';
import '../data/catalog.dart';
import '../models/inventory.dart';
import 'product_form.dart';
import 'movement_dialog.dart';
import 'history.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const HomeScreen({super.key,required this.onLogout});
  @override State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int tab=0; String search='',category='Todos'; String? supplier; bool lowOnly=false;
  final searchController=TextEditingController();
  @override void dispose(){searchController.dispose();super.dispose();}
  late Future<List<Product>> data;
  @override void initState(){super.initState();data=InventoryDb.instance.products();}
  Future<void> refresh() async {final next=InventoryDb.instance.products();setState(()=>data=next);try{await next;}catch(_){} }
  Future<void> edit([Product? p]) async {List<Product> all; try {all=await data;} catch (_) {if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('No se pudo abrir el inventario.')));return;} if(!mounted)return; final suppliers=<String>{...initialSuppliers,...all.map((p)=>p.supplier)}.toList(); final result=await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>ProductForm(product:p,initialSupplier:supplier,suppliers:suppliers)));if(mounted&&result==true){await refresh();if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Producto guardado.')));}}
  Future<void> move(Product p,bool incoming) async {final result=await showDialog<bool>(context:context,barrierDismissible:false,builder:(_)=>MovementDialog(product:p,incoming:incoming));if(mounted&&result==true){await refresh();if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Movimiento registrado.')));}}
  String normalized(String s)=>s.toLowerCase().replaceAll('á','a').replaceAll('é','e').replaceAll('í','i').replaceAll('ó','o').replaceAll('ú','u').replaceAll('ü','u');
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(tab==0?'Mi inventario':'Historial'),actions:[IconButton(onPressed:widget.onLogout,tooltip:'Cerrar sesión',icon:const Icon(Icons.logout))]),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [NavigationDestination(icon:Icon(Icons.inventory_2_outlined),selectedIcon:Icon(Icons.inventory_2),label:'Inventario'),NavigationDestination(icon:Icon(Icons.history),label:'Historial')]),
    floatingActionButton:tab==0?FloatingActionButton.extended(onPressed:()=>edit(),backgroundColor:const Color(0xffb91c28),foregroundColor:Colors.white,icon:const Icon(Icons.add),label:const Text('Nuevo producto')):null,
    body:tab==1?const HistoryScreen():FutureBuilder<List<Product>>(future:data,builder:(context,snapshot){
      if(snapshot.connectionState==ConnectionState.waiting&&!snapshot.hasData)return const Center(child:CircularProgressIndicator());
      if(snapshot.hasError)return Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('No se pudo abrir el inventario.'),TextButton(onPressed:refresh,child:const Text('Reintentar'))]));
      final all=snapshot.data??[]; final count=all.where((p)=>p.low).length;
      final suppliers=<String>{...initialSuppliers,...all.map((p)=>p.supplier)}.toList();
      final selectedSupplier=suppliers.contains(supplier)?supplier:null;
      final filtered=all.where((p)=>(selectedSupplier==null||p.supplier==selectedSupplier)&&(category=='Todos'||p.category==category)&&(!lowOnly||p.low)&&normalized(p.name).contains(normalized(search.trim()))).toList();
      final groups=<String,List<Product>>{for(final s in suppliers) if(filtered.any((p)=>p.supplier==s)) s:filtered.where((p)=>p.supplier==s).toList()};
      return RefreshIndicator(onRefresh:refresh,child:ListView.builder(padding:const EdgeInsets.fromLTRB(16,16,16,105),physics:const AlwaysScrollableScrollPhysics(),itemCount:groups.length+1+(filtered.isEmpty?1:0),itemBuilder:(context,index){
        if(index==0)return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('¡Hola, Mariana!',style:TextStyle(fontSize:23,fontWeight:FontWeight.w800)),const SizedBox(height:4),const Text('Selecciona un proveedor para revisar su stock.'),const SizedBox(height:16),
          Row(children:[Expanded(child:_metric('Productos',all.length,Icons.inventory_2_outlined,false,()=>setState((){lowOnly=false;category='Todos';supplier=null;search='';searchController.clear();}))),const SizedBox(width:10),Expanded(child:_metric('Stock bajo',count,Icons.warning_amber_rounded,true,()=>setState(()=>lowOnly=!lowOnly)))]),const SizedBox(height:16),
          TextField(controller:searchController,onChanged:(v)=>setState(()=>search=v),decoration:const InputDecoration(hintText:'Buscar producto…',prefixIcon:Icon(Icons.search))),const SizedBox(height:12),
          DropdownButtonFormField<String>(key:ValueKey('supplier:$selectedSupplier'),initialValue:selectedSupplier??'',isExpanded:true,decoration:const InputDecoration(labelText:'Proveedor o grupo'),items:[const DropdownMenuItem(value:'',child:Text('Todos los proveedores')),...suppliers.map((s)=>DropdownMenuItem(value:s,child:Text(s)))],onChanged:(v)=>setState(()=>supplier=v==''?null:v)),const SizedBox(height:12),
          DropdownButtonFormField<String>(key:ValueKey(category),initialValue:category,decoration:const InputDecoration(labelText:'Categoría'),items:['Todos',...categories].map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(),onChanged:(v)=>setState(()=>category=v!)),
          SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Solo productos con stock bajo'),value:lowOnly,onChanged:(v)=>setState(()=>lowOnly=v)),
          Text('${filtered.length} productos',style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:8),
        ]);
        if(filtered.isEmpty)return Padding(padding:const EdgeInsets.symmetric(vertical:40),child:Column(children:[Icon(Icons.inventory_2_outlined,size:52,color:Colors.grey.shade500),const SizedBox(height:12),Text(all.isEmpty?'Agrega tu primer producto con el botón Nuevo producto.':'No hay productos que coincidan con los filtros.',textAlign:TextAlign.center)]));
        final group=groups.entries.elementAt(index-1);
        final expanded=selectedSupplier!=null||search.trim().isNotEmpty||lowOnly||category!='Todos';
        final low=group.value.where((p)=>p.low).length;
        return Card(color:Colors.white,elevation:0,margin:const EdgeInsets.only(bottom:12),child:ExpansionTile(
          key:PageStorageKey('provider:${group.key}:$expanded'),initiallyExpanded:expanded,maintainState:false,
          leading:const Icon(Icons.local_shipping_outlined),title:Text(group.key,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
          subtitle:Text('${group.value.length} productos · $low con stock bajo'),
          childrenPadding:const EdgeInsets.fromLTRB(8,0,8,8),children:group.value.map(_product).toList(),
        ));
      }));
    }),
  );
  Widget _metric(String label,int value,IconData icon,bool warning,VoidCallback action)=>Card(color:warning?const Color(0xffffe4e6):Colors.white,elevation:0,child:InkWell(borderRadius:BorderRadius.circular(12),onTap:action,child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:warning?const Color(0xffa51624):Colors.black87),const SizedBox(height:6),Text('$value',style:TextStyle(fontSize:28,fontWeight:FontWeight.bold,color:warning?const Color(0xffa51624):Colors.black87)),Text(label)]))));
  Widget _product(Product p)=>Card(color:p.low?const Color(0xffffe4e6):Colors.white,elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:BorderSide(color:p.low?const Color(0xffe78e96):const Color(0xffe6e2e2))),margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Expanded(child:Text(p.name,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold))),IconButton(onPressed:()=>edit(p),tooltip:'Editar producto',icon:const Icon(Icons.edit_outlined))]),Text(p.category,style:const TextStyle(color:Colors.black54)),const SizedBox(height:8),
    Wrap(spacing:12,runSpacing:4,crossAxisAlignment:WrapCrossAlignment.center,children:[Text('${quantity(p.stock)} ${p.unit}',style:TextStyle(fontSize:26,fontWeight:FontWeight.w800,color:p.low?const Color(0xffa51624):Colors.black87)),Text('Mínimo: ${quantity(p.minimum)}')]),
    if(p.low)const Padding(padding:EdgeInsets.only(top:5),child:Text('¡Queda poco!',style:TextStyle(color:Color(0xffa51624),fontWeight:FontWeight.bold))),
    if(p.notes.isNotEmpty)Padding(padding:const EdgeInsets.only(top:6),child:Text(p.notes,maxLines:2,overflow:TextOverflow.ellipsis)),const SizedBox(height:14),
    Row(children:[Expanded(child:OutlinedButton.icon(onPressed:()=>move(p,true),style:OutlinedButton.styleFrom(foregroundColor:const Color(0xff246b40)),icon:const Icon(Icons.add),label:const Text('Entrada'))),const SizedBox(width:10),Expanded(child:FilledButton.icon(onPressed:p.stock==0?null:()=>move(p,false),icon:const Icon(Icons.remove),label:const Text('Salida')))]),
  ])));
}
