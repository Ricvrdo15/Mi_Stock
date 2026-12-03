import 'package:material_ui/material_ui.dart';
import '../core/quantity.dart';
import '../data/inventory_db.dart';
import '../models/inventory.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override State<HistoryScreen> createState()=>_HistoryScreenState();
}
class _HistoryScreenState extends State<HistoryScreen> {
  DateTime? day=DateTime.now(); String? supplier; late Future<List<Movement>> data;
  @override void initState(){super.initState();data=InventoryDb.instance.history(day);}
  void choose(DateTime? value){setState((){day=value;supplier=null;data=InventoryDb.instance.history(value);});}
  Future<void> pick() async {final now=DateTime.now();final d=await showDatePicker(context:context,initialDate:day??now,firstDate:DateTime(2000),lastDate:DateTime(now.year+10));if(mounted&&d!=null)choose(d);}
  @override Widget build(BuildContext context)=>FutureBuilder<List<Movement>>(future:data,builder:(context,snapshot){
    final all=snapshot.data??[]; final suppliers=all.map((m)=>m.supplier).toSet().toList()..sort(); final moves=all.where((m)=>supplier==null||m.supplier==supplier).toList();
    return ListView.builder(padding:const EdgeInsets.all(16),itemCount:1+(snapshot.connectionState==ConnectionState.waiting||snapshot.hasError||moves.isEmpty?1:moves.length),itemBuilder:(context,i){
      if(i==0)return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Movimientos registrados',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:12),
        OutlinedButton.icon(onPressed:pick,icon:const Icon(Icons.calendar_month),label:Text(day==null?'Elegir fecha':dateLabel(day!))),
        Wrap(spacing:8,children:[ChoiceChip(label:const Text('Hoy'),selected:day!=null&&dateLabel(day!)==dateLabel(DateTime.now()),onSelected:(_)=>choose(DateTime.now())),ChoiceChip(label:const Text('Todo el historial'),selected:day==null,onSelected:(_)=>choose(null))]),const SizedBox(height:12),
        if(snapshot.connectionState==ConnectionState.done&&!snapshot.hasError)...[
          DropdownButtonFormField<String>(key:ValueKey('history:$supplier'),initialValue:suppliers.contains(supplier)?supplier:'',isExpanded:true,decoration:const InputDecoration(labelText:'Proveedor o grupo'),items:[const DropdownMenuItem(value:'',child:Text('Todos los proveedores')),...suppliers.map((s)=>DropdownMenuItem(value:s,child:Text(s)))],onChanged:(v)=>setState(()=>supplier=v==''?null:v)),const SizedBox(height:12),Text(day==null?'Resumen general':'Resumen del día',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17)),const SizedBox(height:8),Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:_summary(moves,true)),const SizedBox(width:8),Expanded(child:_summary(moves,false))]),const SizedBox(height:16),Text('${moves.length} movimientos',style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:8)],
      ]);
      if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:Padding(padding:EdgeInsets.all(24),child:CircularProgressIndicator()));
      if(snapshot.hasError)return TextButton(onPressed:()=>choose(day),child:const Text('No se pudo cargar. Reintentar'));
      if(moves.isEmpty)return const Padding(padding:EdgeInsets.all(24),child:Text('No hay movimientos registrados para esta selección.',textAlign:TextAlign.center));
      final m=moves[i-1];final color=m.incoming?const Color(0xff246b40):const Color(0xffa51624);
      return Card(color:Colors.white,elevation:0,margin:const EdgeInsets.only(bottom:9),child:Padding(padding:const EdgeInsets.all(13),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[CircleAvatar(backgroundColor:m.incoming?const Color(0xffe2f2e7):const Color(0xffffe4e6),child:Icon(m.incoming?Icons.south_west:Icons.north_east,color:color)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(m.name,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),Text(m.supplier),Text('${dateLabel(m.date)} · ${timeLabel(m.date)}'),Text('${m.incoming?'Entrada':'Salida'} · Stock: ${quantity(m.resulting)} ${m.unit}')])),const SizedBox(width:6),Flexible(child:Text('${m.incoming?'+':'−'}${quantity(m.amount)} ${m.unit}',textAlign:TextAlign.end,style:TextStyle(color:color,fontWeight:FontWeight.bold,fontSize:16)))])));
    });
  });
  Widget _summary(List<Movement> moves,bool incoming){final subset=moves.where((m)=>m.incoming==incoming);int total(String unit)=>subset.where((m)=>m.unit==unit).fold<int>(0,(sum,m)=>sum+m.amount);final color=incoming?const Color(0xff246b40):const Color(0xffa51624);return Card(elevation:0,color:incoming?const Color(0xffe2f2e7):const Color(0xffffe4e6),child:Padding(padding:const EdgeInsets.all(13),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(incoming?'Entradas':'Salidas',style:TextStyle(color:color,fontWeight:FontWeight.bold)),const SizedBox(height:8),Text('${quantity(total('kg'))} kg',style:TextStyle(color:color,fontSize:21,fontWeight:FontWeight.bold)),Text('${quantity(total('unidad'))} unidades',style:TextStyle(color:color)),const SizedBox(height:6),Text('${subset.length} movimientos')])));}
}
