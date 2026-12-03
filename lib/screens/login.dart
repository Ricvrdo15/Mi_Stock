import 'package:material_ui/material_ui.dart';
import '../core/quantity.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onAllowed;
  const LoginScreen({super.key, required this.onAllowed});
  @override State<LoginScreen> createState()=>_LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final name = TextEditingController();
  bool denied = false;
  void submit() { if (authorized(name.text)) { widget.onAllowed(); } else { setState(()=>denied=true); } }
  @override void dispose(){name.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:const Color(0xff181818),body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const Center(child:CircleAvatar(radius:42,backgroundColor:Color(0xffb91c28),child:Icon(Icons.inventory_2_outlined,color:Colors.white,size:42))),
    const SizedBox(height:24),const Text('Mi Stock',textAlign:TextAlign.center,style:TextStyle(color:Colors.white,fontSize:30,fontWeight:FontWeight.bold)),
    const SizedBox(height:8),const Text('Tu stock, siempre al día.',textAlign:TextAlign.center,style:TextStyle(color:Colors.white70,fontSize:16)),
    const SizedBox(height:36),TextField(controller:name,autocorrect:false,textInputAction:TextInputAction.go,onSubmitted:(_)=>submit(),onChanged:(_){if(denied)setState(()=>denied=false);},decoration:InputDecoration(labelText:'Nombre de usuario',prefixIcon:const Icon(Icons.person_outline),errorText:denied?'Acceso denegado. Usuario no autorizado.':null,errorMaxLines:2,errorStyle:const TextStyle(color:Color(0xffffb4ab)))),
    const SizedBox(height:16),FilledButton.icon(onPressed:submit,icon:const Icon(Icons.login),label:const Text('Ingresar')),
    const SizedBox(height:30),const Text('Uso local · Sin conexión a internet',textAlign:TextAlign.center,style:TextStyle(color:Colors.white60)),
  ]))))));
}
