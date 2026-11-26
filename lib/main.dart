import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
void main() => runApp(const MaterialApp(debugShowCheckedModeBanner:false, home: Bridge(), themeMode: ThemeMode.dark));
class Bridge extends StatefulWidget {
  const Bridge({super.key});
  @override State<Bridge> createState()=>_BridgeState();
}
class _BridgeState extends State<Bridge> {
  static const ch=MethodChannel('virtual_ftms_bike/ble');
  Map<dynamic,dynamic> data={};
  List<String> logs=[];
  String? address;
  String message='';
  double factor=1;
  bool active=false, busy=false;
  Timer? timer;
  @override void initState(){super.initState(); load(); timer=Timer.periodic(const Duration(seconds:1),(_)=>refresh());}
  Future<void> load() async {try {final f=await ch.invokeMethod<double>('settings'); if(mounted) setState(()=>factor=((f??1)*20).round()/20);} catch(e){if(mounted)setState(()=>message='$e');}}
  Future<void> refresh() async {try {final d=await ch.invokeMapMethod<dynamic,dynamic>('state'); final l=await ch.invokeListMethod<String>('logs'); if(mounted)setState((){data=d??{};logs=l??[];});}catch(_) {}}
  Future<void> action(String method,[Map<String,dynamic>? args]) async {if(busy)return;setState(()=>busy=true);try{final r=await ch.invokeMethod(method,args);if(mounted)setState((){message=r?.toString()??'';if(method=='start')active=true;if(method=='stop')active=false;});await refresh();}catch(e){if(mounted)setState(()=>message='$e');}finally{if(mounted)setState(()=>busy=false);}}
  Future<void> change(double v) async {setState(()=>factor=v);try{await ch.invokeMethod('factor',{'factor':v});}catch(e){if(mounted)setState(()=>message='$e');}}
  @override void dispose(){timer?.cancel();super.dispose();}
  Widget metric(String name,String value)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(children:[Text(name),Text(value,style:const TextStyle(fontSize:26,fontWeight:FontWeight.bold))])));
  @override Widget build(BuildContext context){final devices=(data['devices'] as List? ?? []).cast<Map>();return Scaffold(appBar:AppBar(title:const Text('FTMS Bridge v3')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
    const Text('DrumFit • potência ajustável',style:TextStyle(fontSize:22)),
    OutlinedButton(onPressed:active||busy?null:()=>action('scan'),child:const Text('Procurar bicicletas BLE (12 s)')),
    DropdownButton<String>(isExpanded:true,value:devices.any((d)=>d['address']==address)?address:null,hint:const Text('Selecionar DrumFit'),items:devices.map((d)=>DropdownMenuItem<String>(value:d['address'] as String,child:Text('${d['name']} • ${d['address']}',overflow:TextOverflow.ellipsis))).toList(),onChanged:active?null:(v)=>setState(()=>address=v)),
    FilledButton(onPressed:busy||(!active&&address==null)?null:()=>active?action('stop'):action('start',{'address':address,'speed':0,'cadence':0,'power':0}),child:Text(active?'Parar bridge':'Iniciar bridge')),
    Text('Bicicleta: ${data['source']??'Desligada'} | FTMS: ${data['running']==true?'A anunciar':'Parado'} | Clientes: ${data['clients']??0}'),Text(message),
    Row(children:[Expanded(child:metric('Original','${data['power']??0} W')),Expanded(child:metric('Transmitida','${data['corrected']??0} W'))]),
    Row(children:[Expanded(child:metric('Cadência','${data['cadence']??0} rpm')),Expanded(child:metric('Velocidade','${data['speed']??0} km/h'))]),
    Text('Multiplicador ×${factor.toStringAsFixed(2)}',style:const TextStyle(fontSize:22)),
    Slider(value:factor,min:.5,max:5,divisions:90,onChanged:change),
    Wrap(spacing:8,children:[for(final n in <double>[1,1.5,2,2.5,3,4,5]) OutlinedButton(onPressed:()=>change(n),child:Text('×$n'))]),
    const Text('Potência estimada: apenas para simulação individual. Mantém a aplicação aberta.'),
    Row(children:[const Expanded(child:Text('Diagnóstico BLE')),TextButton(onPressed:()=>action('clearLogs'),child:const Text('Limpar')),TextButton(onPressed:()=>Clipboard.setData(ClipboardData(text:logs.join('\n'))),child:const Text('Copiar'))]),
    SelectableText(logs.join('\n'),style:const TextStyle(fontSize:11,fontFamily:'monospace'))
  ])));}
}
