import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core.dart';

const ink=Color(0xFF17333A), teal=Color(0xFF087E78), dark=Color(0xFF103C40),
  bg=Color(0xFFF4F8F7), muted=Color(0xFF506B70), pale=Color(0xFFE6F4EF),
  line=Color(0xFFDCE8E5), amber=Color(0xFF805D2C);
const privacyPolicyUrl='https://appdeveloperyas-web.github.io/DentaWise-Mobile/privacy.html';
const storageKey='dentawise_mobile_demo_v1';
String newId()=>DateTime.now().microsecondsSinceEpoch.toString();
String initials(String text)=>text.trim().split(RegExp(r'\s+')).where((x)=>x.isNotEmpty).take(2).map((x)=>x[0].toUpperCase()).join();
double parsed(String s)=>double.tryParse(s.trim().replaceAll(',', ''))??double.nan;
String displayRate(double value)=>value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
bool validMoney(String s){final n=parsed(s);return RegExp(r'^(?:\d+|\d{1,3}(?:,\d{3})+)(?:\.\d{1,2})?$').hasMatch(s.trim())&&n.isFinite&&n>=0&&n<=1000000;}
void main(){WidgetsFlutterBinding.ensureInitialized();runApp(const DentaWiseApp());}

class DentaWiseApp extends StatelessWidget{
  final WorkspaceStorage? storage;
  const DentaWiseApp({super.key, this.storage});
  @override Widget build(BuildContext context){
    final scheme=ColorScheme.fromSeed(seedColor:teal,brightness:Brightness.light,surface:Colors.white);
    return MaterialApp(title:'DentaWise',debugShowCheckedModeBanner:false,
      theme:ThemeData(useMaterial3:true,colorScheme:scheme,scaffoldBackgroundColor:bg,
        appBarTheme:const AppBarTheme(backgroundColor:bg,foregroundColor:ink,elevation:0,scrolledUnderElevation:0,centerTitle:false),
        textTheme:const TextTheme(headlineMedium:TextStyle(fontSize:30,fontWeight:FontWeight.w800,letterSpacing:-1.1,color:ink),
          titleLarge:TextStyle(fontSize:20,fontWeight:FontWeight.w700,color:ink),titleMedium:TextStyle(fontSize:16,fontWeight:FontWeight.w700,color:ink),
          bodyMedium:TextStyle(fontSize:14,color:ink),bodySmall:TextStyle(fontSize:12,color:muted)),
        filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:teal,foregroundColor:Colors.white,minimumSize:const Size(0,48),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12)))),
        outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(foregroundColor:teal,minimumSize:const Size(0,46),side:const BorderSide(color:line),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12)))),
        inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,contentPadding:const EdgeInsets.symmetric(horizontal:14,vertical:15),
          border:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:line)),
          enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:line)),
          focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:teal,width:1.5))),
        navigationBarTheme:const NavigationBarThemeData(backgroundColor:Colors.white,indicatorColor:pale,height:70,labelBehavior:NavigationDestinationLabelBehavior.alwaysShow)),
      home:Home(storage:storage));
  }
}

/// A small persistence boundary: production keeps sample data on-device; widget
/// tests can exercise the exact same UI with an isolated fictional workspace.
abstract class WorkspaceStorage {
  Future<String?> read();
  Future<void> write(String value);
}
class PreferencesWorkspaceStorage implements WorkspaceStorage {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  @override Future<String?> read() => _prefs.getString(storageKey);
  @override Future<void> write(String value) => _prefs.setString(storageKey,value);
}
class Home extends StatefulWidget {
  final WorkspaceStorage? storage;
  const Home({super.key, this.storage});
  @override State<Home> createState()=>_HomeState();
}
class _HomeState extends State<Home>{
  late final WorkspaceStorage storage = widget.storage ?? PreferencesWorkspaceStorage();
  Workspace data=Workspace.demo();
  bool loading=true, needsWorkspace=false;
  String? loadWarning;
  int page=0;
  String morePage='menu', selectedPlan='p1', expenseFilter='all';
  final quote=TextEditingController(text:'450'),eligible=TextEditingController(text:'450'),rate=TextEditingController(text:'80'),deductible=TextEditingController(text:'0'),manualBalance=TextEditingController(text:'1000');
  Future<void> saveQueue=Future.value();
  @override void initState(){super.initState();load();}
  Future<void> load()async{
    try{final raw=await storage.read();if(raw!=null){data=Workspace.fromJson(jsonDecode(raw) as Map<String,dynamic>);}else{needsWorkspace=true;}}
    catch(_){loadWarning='Saved sample data could not be read. Demo values are shown; stored data was not overwritten.';}
    if(!mounted)return;
    setState((){loading=false;selectedPlan=data.plans.isEmpty?'none':data.plans.first.id;rate.text=data.plan(selectedPlan)==null?'0':displayRate(data.plan(selectedPlan)!.rate);});
  }
  void update(VoidCallback action,[String? message]){
    setState(action);
    final snapshot=jsonEncode(data.toJson());
    saveQueue=saveQueue.catchError((Object _){ }).then((_)async{try{await storage.write(snapshot);}catch(_){if(mounted)snack('Changes could not be saved; export sample data before closing.');}});
    if(message!=null)snack(message);
  }
  void snack(String message){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message),behavior:SnackBarBehavior.floating));}
  void navigate(int index,{String destination='menu'}){setState((){page=index;if(index==4)morePage=destination;});}
  @override void dispose(){quote.dispose();eligible.dispose();rate.dispose();deductible.dispose();manualBalance.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final back=page==4&&morePage!='menu';
    final ios=Theme.of(context).platform==TargetPlatform.iOS;
    return Scaffold(
      appBar:ios?CupertinoNavigationBar(backgroundColor:bg,transitionBetweenRoutes:false,leading:back?CupertinoButton(padding:EdgeInsets.zero,onPressed:()=>setState(()=>morePage='menu'),child:const Icon(CupertinoIcons.back,color:teal,semanticLabel:'Back')):null,middle:const Text('DentaWise',style:TextStyle(color:ink,fontWeight:FontWeight.w700)),trailing:const Text('DEMO',style:TextStyle(color:teal,fontSize:12,fontWeight:FontWeight.w700))):AppBar(leading:back?IconButton(onPressed:()=>setState(()=>morePage='menu'),icon:const Icon(Icons.arrow_back),tooltip:'Back'):null,
        title:Row(children:[Container(width:36,height:36,decoration:BoxDecoration(color:teal,borderRadius:BorderRadius.circular(12)),child:const Icon(Icons.auto_awesome_rounded,color:Colors.white,size:21)),const SizedBox(width:9),const Flexible(child:Text('DentaWise',maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:22,fontWeight:FontWeight.w800,letterSpacing:-.65))),]),
        actions:[const Padding(padding:EdgeInsets.symmetric(vertical:11,horizontal:8),child:Chip(label:Text('DEMO',style:TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:teal)),backgroundColor:pale,side:BorderSide.none,padding:EdgeInsets.all(0))),IconButton(onPressed:()=>navigate(4,destination:'about'),icon:const Icon(Icons.info_outline),tooltip:'About DentaWise')]),
      body:loading?const Center(child:CircularProgressIndicator.adaptive()):needsWorkspace?welcome():SafeArea(top:false,child:LayoutBuilder(builder:(context,constraints){
        return Align(alignment:Alignment.topCenter,child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:680),
          child:ListView(key:ValueKey('$page-$morePage'),padding:const EdgeInsets.fromLTRB(18,10,18,24),children:[
            if(loadWarning!=null)...[notice('Storage warning',loadWarning!,warning:true),const SizedBox(height:12)],
            ...(switch(page){0=>dashboard(),1=>plans(),2=>estimator(),3=>expenses(),_=>more()}),
            const SizedBox(height:16),
            const Text('Sample data only · Estimates are not coverage guarantees.',style:TextStyle(color:muted,fontSize:12),textAlign:TextAlign.center),
          ])));
      })),
      bottomNavigationBar:loading||needsWorkspace?null:ios?CupertinoTabBar(currentIndex:page,activeColor:teal,inactiveColor:muted,backgroundColor:Colors.white,onTap:(i)=>navigate(i),items:const [
        BottomNavigationBarItem(icon:Icon(CupertinoIcons.house),activeIcon:Icon(CupertinoIcons.house_fill),label:'Home'),
        BottomNavigationBarItem(icon:Icon(CupertinoIcons.creditcard),activeIcon:Icon(CupertinoIcons.creditcard_fill),label:'Benefits'),
        BottomNavigationBarItem(icon:Icon(CupertinoIcons.chart_bar),label:'Estimate'),
        BottomNavigationBarItem(icon:Icon(CupertinoIcons.doc_text),label:'Expenses'),
        BottomNavigationBarItem(icon:Icon(CupertinoIcons.ellipsis),label:'More'),
      ]):NavigationBar(selectedIndex:page,onDestinationSelected:(i)=>navigate(i),destinations:const [
        NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'Home'),
        NavigationDestination(icon:Icon(Icons.wallet_outlined),selectedIcon:Icon(Icons.wallet),label:'Benefits'),
        NavigationDestination(icon:Icon(Icons.calculate_outlined),selectedIcon:Icon(Icons.calculate),label:'Estimate'),
        NavigationDestination(icon:Icon(Icons.receipt_long_outlined),label:'Expenses'),
        NavigationDestination(icon:Icon(Icons.more_horiz),label:'More'),
      ]),
    );
  }

  void startWorkspace(bool sample){update((){data=sample?Workspace.demo():Workspace.empty();needsWorkspace=false;selectedPlan=sample?'p1':'none';rate.text=sample?'80':'0';});}
  void openPrivatePlanner(){Navigator.of(context).push(Theme.of(context).platform==TargetPlatform.iOS?CupertinoPageRoute<void>(builder:(_)=>const PrivatePlannerPage()):MaterialPageRoute<void>(builder:(_)=>const PrivatePlannerPage()));}
  Widget welcome()=>SafeArea(top:false,child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),child:ListView(shrinkWrap:true,padding:const EdgeInsets.all(24),children:[
    const Icon(CupertinoIcons.shield_lefthalf_fill,size:58,color:teal),space(20),
    heading('Plan your dental costs','Estimate your share of dental expenses privately, or explore a sample household.'),
    card(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      titleRow('Choose your starting point'),space(12),
      FilledButton(onPressed:openPrivatePlanner,child:const Text('Plan privately')),
      space(10),OutlinedButton(onPressed:()=>startWorkspace(true),child:const Text('Explore sample workspace')),
      space(10),OutlinedButton(onPressed:()=>startWorkspace(false),child:const Text('Start a blank workspace')),
    ])),space(),notice('Privacy first','No account or insurer connection. Private planning numbers are not saved. Use invented details in the sample workspace.'),
    space(),TextButton(onPressed:openPrivacyPolicy,child:const Text('Privacy policy')),
  ]))));
  Future<void> openPrivacyPolicy()async{try{if(!await launchUrl(Uri.parse(privacyPolicyUrl),mode:LaunchMode.externalApplication)&&mounted)snack('Could not open the privacy policy.');}catch(_){if(mounted)snack('Could not open the privacy policy.');}}

  Widget heading(String title,String sub)=>Padding(padding:const EdgeInsets.only(bottom:18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:7),Text(sub,style:const TextStyle(color:muted,fontSize:14,height:1.4))]));
  Widget space([double h=14])=>SizedBox(height:h);
  Widget card(Widget child,{Color color=Colors.white,EdgeInsets padding=const EdgeInsets.all(18)})=>Container(
    width:double.infinity,padding:padding,decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(20),
      border:Border.all(color:color==Colors.white?line:color),boxShadow:color==Colors.white?[const BoxShadow(color:Color(0x0717333A),blurRadius:12,offset:Offset(0,4))]:null),child:child);
  Widget titleRow(String title,{String? sub,Widget? action})=>Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:Theme.of(context).textTheme.titleLarge),
      if(sub!=null)...[const SizedBox(height:4),Text(sub,style:const TextStyle(color:muted,fontSize:12))]])),if(action!=null)action]);
  Widget notice(String title,String message,{bool warning=false})=>card(Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Icon(warning?Icons.info_outline:Icons.lightbulb_outline,color:warning?amber:teal),const SizedBox(width:11),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:TextStyle(color:warning?amber:dark,fontWeight:FontWeight.w700)),const SizedBox(height:4),
    Text(message,style:TextStyle(color:warning?amber:muted,fontSize:13,height:1.4))]))]),color:warning?const Color(0xFFFFF3DA):pale,padding:const EdgeInsets.all(14));
  Widget empty(String title,String msg)=>Padding(padding:const EdgeInsets.symmetric(vertical:15),child:Column(children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:5),Text(msg,textAlign:TextAlign.center,style:const TextStyle(color:muted,fontSize:13))]));
  Widget smallStat(String label,String value,IconData icon)=>card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Icon(icon,color:teal,size:17),const SizedBox(width:6),Expanded(child:Text(label,style:const TextStyle(color:muted,fontWeight:FontWeight.w600,fontSize:12)))]),
    const SizedBox(height:10),FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(value,style:const TextStyle(color:ink,fontSize:23,fontWeight:FontWeight.w800,letterSpacing:-.75)))]),padding:const EdgeInsets.all(14));
  Widget balanceCard(){final ratio=data.max==0?0.0:(data.used/data.max).clamp(0.0,1.0).toDouble();return card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[const Icon(Icons.account_balance_wallet_outlined,color:Color(0xFFBDE9DD)),const SizedBox(width:8),Expanded(child:Text(data.plans.any((p)=>!p.currentOn(DateTime.now()))?'Recorded household coverage':'Available household coverage',style:const TextStyle(color:Color(0xFFC5E3DE),fontWeight:FontWeight.w600,fontSize:14))),Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:const Color(0xFF31595B),borderRadius:BorderRadius.circular(18)),child:const Text('CAD',style:TextStyle(color:Colors.white,fontSize:11)))]),
    const SizedBox(height:17),FittedBox(alignment:Alignment.centerLeft,fit:BoxFit.scaleDown,child:Text(money(data.left),style:const TextStyle(color:Colors.white,fontSize:43,fontWeight:FontWeight.w800,letterSpacing:-2))),
    const SizedBox(height:8),Text('${data.plans.length} plans · ${money(data.max)} annual maximum',style:const TextStyle(color:Color(0xFFBDE0DB),fontSize:13)),
    const SizedBox(height:21),ClipRRect(borderRadius:BorderRadius.circular(12),child:LinearProgressIndicator(value:ratio,minHeight:9,backgroundColor:const Color(0xFF416666),valueColor:const AlwaysStoppedAnimation(Color(0xFF69CDB4)))),
    const SizedBox(height:9),Row(children:[Expanded(child:Text('${(ratio*100).round()}% used',style:const TextStyle(color:Color(0xFFC6E1DC),fontSize:12))),Text('${money(data.used)} used',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700,fontSize:12))])]),color:dark,padding:const EdgeInsets.all(22));}
  Widget planLine(Plan p,int index){final used=p.used(data.expenses),left=p.left(data.expenses);final percent=p.maximum<=0?0.0:(used/p.maximum).clamp(0.0,1.0).toDouble();return Padding(padding:const EdgeInsets.symmetric(vertical:12),child:Column(children:[
    Row(children:[CircleAvatar(radius:20,backgroundColor:index.isEven?pale:const Color(0xFFECEBFA),foregroundColor:index.isEven?teal:const Color(0xFF6457A1),child:Text(initials(p.member),style:const TextStyle(fontSize:13,fontWeight:FontWeight.w800))),const SizedBox(width:10),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(p.member,style:const TextStyle(fontWeight:FontWeight.w700),overflow:TextOverflow.ellipsis),Text(p.provider,style:const TextStyle(color:muted,fontSize:12),overflow:TextOverflow.ellipsis)])),
      const SizedBox(width:7),Column(crossAxisAlignment:CrossAxisAlignment.end,children:[Text(money(left),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:15,color:teal)),Text(p.currentOn(DateTime.now())?'remaining':'recorded',style:const TextStyle(color:muted,fontSize:11))])]),
    const SizedBox(height:12),ClipRRect(borderRadius:BorderRadius.circular(10),child:LinearProgressIndicator(value:percent,minHeight:8,backgroundColor:pale,valueColor:const AlwaysStoppedAnimation(teal))),
    const SizedBox(height:6),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Flexible(child:Text('${money(used)} used',style:const TextStyle(color:muted,fontSize:12))),const SizedBox(width:8),Flexible(child:Text('of ${money(p.maximum)}',textAlign:TextAlign.end,style:const TextStyle(color:muted,fontSize:12)))])
  ]));}
  List<Widget> dashboard(){
    final renewals=data.plans.where((p)=>(daysUntil(p.renewal)??-1)>=0).toList()..sort((a,b)=>a.renewal.compareTo(b.renewal));
    final upcoming=renewals.isNotEmpty?renewals.first:null, overdue=data.plans.any((p)=>!p.currentOn(DateTime.now()));
    final recent=data.expenses.toList()..sort((a,b)=>b.date.compareTo(a.date));
    return [heading('Your dental benefits','Understand your coverage before you book.'),balanceCard(),space(),
      Row(children:[Expanded(child:smallStat('Benefits used',money(data.used),Icons.trending_up)),const SizedBox(width:11),Expanded(child:smallStat('Next renewal',upcoming==null?'Not set':'${daysUntil(upcoming.renewal)} days',Icons.event_available_outlined))]),space(),
      if(overdue)...[notice('Review benefit periods','Recorded totals may include periods that are not current. Confirm dates and starting usage before estimating.',warning:true),space()],
      if(upcoming!=null&&(daysUntil(upcoming.renewal)??100)<=45)...[notice('${upcoming.member}’s plan renews soon','Renewal date: ${prettyDate(upcoming.renewal)}. Confirm balances before booking.'),space()],
      Row(children:[Expanded(child:FilledButton.icon(onPressed:()=>navigate(2),icon:const Icon(Icons.calculate_outlined),label:const Text('Estimate cost'))),const SizedBox(width:10),
        Expanded(child:OutlinedButton.icon(onPressed:()=>editExpense(),icon:const Icon(Icons.add),label:const Text('Add expense')))]),space(),
      OutlinedButton.icon(onPressed:openPrivatePlanner,icon:const Icon(Icons.calculate_outlined),label:const Text('Plan privately')),space(),
      card(Column(children:[titleRow('Household coverage',sub:'Annual benefit by member',action:TextButton(onPressed:()=>navigate(1),child:const Text('Manage'))),
        if(data.plans.isEmpty)empty('No benefit plans','Add a sample plan to get started.') else for(int i=0;i<data.plans.length;i++)...[
          if(i>0)const Divider(height:1,color:line),planLine(data.plans[i],i)]])),space(),
      card(Column(children:[titleRow('Recent expenses',sub:'Recorded invoices and payments',action:TextButton(onPressed:()=>navigate(3),child:const Text('View all'))),
        if(recent.isEmpty)empty('No expenses yet','Add a sample invoice.') else for(final e in recent.take(3))expenseRow(e,actions:false)])),space(),
      card(Column(children:[titleRow('Upcoming visit',action:TextButton(onPressed:()=>navigate(4,destination:'appointments'),child:const Text('View all'))),
        if(!data.appointments.any((a)=>!a.done&&(daysUntil(a.date)??-1)>=0))empty('Nothing scheduled','Add a sample appointment.') else
          for(final a in (data.appointments.where((a)=>!a.done&&(daysUntil(a.date)??-1)>=0).toList()..sort((a,b)=>a.date.compareTo(b.date))).take(2))appointmentRow(a,actions:false)])),
    ];
  }
  Widget detail(String label,String value,{Color labelColor=muted,Color valueColor=ink})=>Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:Text(label,style:TextStyle(color:labelColor,fontSize:13))),const SizedBox(width:8),Flexible(child:Text(value,textAlign:TextAlign.right,style:TextStyle(fontWeight:FontWeight.w700,color:valueColor,fontSize:13)))]));
  List<Widget> plans()=>[heading('My benefits','Manage independent plans for your household.'),FilledButton.icon(onPressed:()=>editPlan(),icon:const Icon(Icons.add),label:const Text('Add benefit plan')),space(),
    if(data.plans.isEmpty)card(empty('No plans added','Enter a fictional plan to track coverage.')) else for(int i=0;i<data.plans.length;i++)...[card(Column(children:[
      planLine(data.plans[i],i),const Divider(color:line),detail('Benefit period start',prettyDate(data.plans[i].periodStart)),detail('Next renewal',prettyDate(data.plans[i].renewal)),detail('Estimated default rate','${displayRate(data.plans[i].rate)}%'),
      detail('Starting usage',money(data.plans[i].startingUsed)),detail('Logged reimbursements',money(data.plans[i].used(data.expenses)-data.plans[i].startingUsed)),
      if(!data.plans[i].currentOn(DateTime.now()))notice('Benefit period is not current','Confirm the plan dates and usage. Estimates are paused for this plan.',warning:true),
      if((daysUntil(data.plans[i].renewal)??1)<=0)TextButton(onPressed:()=>editPlan(data.plans[i],true),child:const Text('Start new benefit period')),
      space(9),Row(children:[Expanded(child:OutlinedButton.icon(onPressed:()=>editPlan(data.plans[i]),icon:const Icon(Icons.edit_outlined,size:18),label:const Text('Edit'))),const SizedBox(width:10),IconButton(onPressed:()=>removePlan(data.plans[i]),icon:const Icon(Icons.delete_outline,color:Colors.redAccent),tooltip:'Remove plan')])])),space()],
    const Text('This MVP tracks plans independently and does not coordinate two insurance plans. Starting usage must exclude expenses recorded here.',style:TextStyle(color:muted,fontSize:13))];
  List<Widget> estimator(){
    if(selectedPlan!='none'&&selectedPlan!='manual'&&data.plan(selectedPlan)==null)selectedPlan='none';
    final p=data.plan(selectedPlan),manual=selectedPlan=='manual';
    final covered=p!=null||manual;
    final valid=validMoney(quote.text)&&validMoney(eligible.text)&&(!covered||(validMoney(rate.text)&&parsed(rate.text)<=100&&validMoney(deductible.text)))&&(!manual||validMoney(manualBalance.text));
    final current=p==null||p.currentOn(DateTime.now());
    final result=valid&&current?Estimate.calculate(quote:parsed(quote.text),eligible:parsed(eligible.text),rate:covered?parsed(rate.text):0,deductible:covered?parsed(deductible.text):0,balance:manual?parsed(manualBalance.text):(p?.left(data.expenses)??0)):null;
    return [heading('Cost estimator','Model what you may pay before a dental visit.'),
      card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        titleRow('Enter a written quote',sub:'Use sample costs and plan assumptions.'),space(),
        DropdownButtonFormField<String>(key:ValueKey(selectedPlan),initialValue:selectedPlan,isExpanded:true,decoration:const InputDecoration(labelText:'Benefit plan'),items:[const DropdownMenuItem(value:'none',child:Text('No coverage')),const DropdownMenuItem(value:'manual',child:Text('Manual sample balance')),for(final p in data.plans)DropdownMenuItem(value:p.id,child:Text(p.member,overflow:TextOverflow.ellipsis))],onChanged:(v)=>setState((){selectedPlan=v??'none';rate.text=selectedPlan=='manual'?'80':(data.plan(selectedPlan)==null?'0':displayRate(data.plan(selectedPlan)!.rate));deductible.text='0';})),space(),
        numberInput(quote,'Quoted cost (CAD)'),space(12),numberInput(eligible,'Eligible fee (CAD)',helper:'Amount the plan considers eligible.'),space(12),
        if(covered)...[numberInput(rate,'Coverage rate (%)'),space(12),numberInput(deductible,'Remaining deductible (CAD)')],if(manual)...[space(12),numberInput(manualBalance,'Manual sample balance (CAD)',helper:'Hypothetical remaining annual benefit.')],if(!valid)const Padding(padding:EdgeInsets.only(top:12),child:Text('Enter valid non-negative amounts (up to two decimal places) and a rate of 0–100%.',style:TextStyle(color:Colors.redAccent,fontSize:13))),
      ])),space(),if(!current)...[notice('Confirm the benefit period','No estimate is calculated using an inactive benefit period. Update your sample plan dates or choose no coverage.',warning:true),TextButton(onPressed:()=>navigate(1),child:const Text('Review benefit plan')),space()],if(result!=null)card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Estimated out-of-pocket',style:TextStyle(color:Color(0xFFC5E3DE),fontSize:15,fontWeight:FontWeight.w700)),const SizedBox(height:9),
        FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(money(result.outOfPocket),style:const TextStyle(color:Colors.white,fontSize:42,letterSpacing:-2,fontWeight:FontWeight.w800))),
        Text('of ${money(result.quote)} quoted total',style:const TextStyle(color:Color(0xFFC5E3DE),fontSize:13)),space(18),
        ClipRRect(borderRadius:BorderRadius.circular(9),child:LinearProgressIndicator(value:result.quote==0?0:result.paid/result.quote,minHeight:10,backgroundColor:const Color(0xFF9DB9C0),valueColor:const AlwaysStoppedAnimation(Color(0xFF69CDB4)))),
        space(12),detail('Estimated insurer payment',money(result.paid),labelColor:const Color(0xFFC5E3DE),valueColor:Colors.white),
        detail('Eligible fee',money(result.eligible),labelColor:const Color(0xFFC5E3DE),valueColor:Colors.white),detail('Deductible applied',money(result.deductible),labelColor:const Color(0xFFC5E3DE),valueColor:Colors.white),detail('Estimated remaining benefits',money(result.remaining),labelColor:const Color(0xFFC5E3DE),valueColor:Colors.white),
        const Divider(color:Color(0xFF52716F)),Text(!covered?'No insurance selected. This assumes you pay the full quote.':result.limited?'The entered remaining balance limits the estimated payment.':'Based on the entered eligible fee, coverage rate, deductible and balance.',style:const TextStyle(color:Color(0xFFE1F1EC),fontSize:13)),
        const SizedBox(height:8),const Text('Not a reimbursement guarantee.',style:TextStyle(color:Color(0xFFC5E3DE),fontSize:12)),
      ]),color:dark),space(),notice('Check before treatment','Confirm the eligible fee, deductibles, exclusions, frequency limits and current balance with your insurer; consult your dental team before changing necessary care.'),
      space(),OutlinedButton.icon(onPressed:()=>navigate(4,destination:'quotes'),icon:const Icon(Icons.compare_arrows),label:const Text('Compare quotes'))];
  }
  Widget numberInput(TextEditingController c,String label,{String? helper})=>TextField(controller:c,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:label,helperText:helper,helperMaxLines:2),onChanged:(_)=>setState((){}));
  Widget expenseRow(Expense e,{bool actions=true})=>Padding(padding:const EdgeInsets.symmetric(vertical:11),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[const CircleAvatar(backgroundColor:pale,foregroundColor:teal,child:Icon(Icons.receipt_long_outlined,size:20)),const SizedBox(width:11),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(e.service,style:const TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:3),Text('${data.plan(e.planId)?.member??'No coverage'} · ${prettyDate(e.date)}',style:const TextStyle(color:muted,fontSize:12))])),
      const SizedBox(width:8),Column(crossAxisAlignment:CrossAxisAlignment.end,children:[Text(money(e.outOfPocket),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:15)),const Text('your cost',style:TextStyle(color:muted,fontSize:11))])]),
    if(actions)...[space(8),detail('Invoice',money(e.invoice)),detail('Insurer paid',money(e.paid)),Row(mainAxisAlignment:MainAxisAlignment.end,children:[TextButton(onPressed:()=>editExpense(e),child:const Text('Edit')),TextButton(onPressed:()=>removeExpense(e),child:const Text('Remove',style:TextStyle(color:Colors.redAccent)))])],const Divider(height:1,color:line)]));
  List<Widget> expenses(){
    if(expenseFilter!='all'&&expenseFilter!='none'&&data.plan(expenseFilter)==null)expenseFilter='all';
    final records=(data.expenses.where((e)=>expenseFilter=='all'||e.planId==expenseFilter).toList()..sort((a,b)=>b.date.compareTo(a.date)));
    final total=records.fold<double>(0,(a,e)=>a+e.invoice),paid=records.fold<double>(0,(a,e)=>a+e.paid);
    return [heading('Dental expenses','Log fictional invoices and reimbursements. Starting plan usage is shown in Benefits.'),FilledButton.icon(onPressed:()=>editExpense(),icon:const Icon(Icons.add),label:const Text('Add expense')),space(),
      Row(children:[Expanded(child:smallStat('Logged insurer payments',money(paid),Icons.check_circle_outline)),const SizedBox(width:10),Expanded(child:smallStat('Out of pocket',money(total-paid),Icons.payments_outlined))]),space(),
      DropdownButtonFormField<String>(key:ValueKey(expenseFilter),initialValue:expenseFilter,isExpanded:true,decoration:const InputDecoration(labelText:'Filter by plan'),items:[const DropdownMenuItem(value:'all',child:Text('All plans')),const DropdownMenuItem(value:'none',child:Text('No coverage')),for(final p in data.plans)DropdownMenuItem(value:p.id,child:Text(p.member))],onChanged:(v)=>setState(()=>expenseFilter=v??'all')),space(),
      card(Column(children:[titleRow('Expense history',sub:'${records.length} records'),if(records.isEmpty)empty('No matching expenses','Add an expense or change the filter.')else for(final e in records)expenseRow(e)]))];
  }
  Widget menuRow(IconData icon,String title,String sub,String destination)=>ListTile(contentPadding:const EdgeInsets.symmetric(vertical:7,horizontal:3),leading:Container(width:42,height:42,decoration:BoxDecoration(color:pale,borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:teal)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text(sub,style:const TextStyle(color:muted,fontSize:12)),trailing:const Icon(Icons.chevron_right,color:muted),onTap:()=>setState(()=>morePage=destination));
  List<Widget> more()=>switch(morePage){
    'appointments'=>appointments(),'quotes'=>quotes(),'resources'=>resources(),'settings'=>settings(),'privacy'=>privacy(),'about'=>about(),
    _=>[heading('More','Keep the rest of your dental planning organized.'),card(Column(children:[
      ListTile(leading:const Icon(Icons.lock_outline,color:teal),title:const Text('Private planner',style:TextStyle(fontWeight:FontWeight.w700)),subtitle:const Text('Temporary numeric-only estimates'),trailing:const Icon(Icons.chevron_right,color:muted),onTap:openPrivatePlanner),const Divider(height:1,color:line),
      menuRow(Icons.calendar_month_outlined,'Appointments','Manage planned and completed visits','appointments'),const Divider(height:1,color:line),
      menuRow(Icons.compare_arrows,'Compare quotes','Compare itemized sample costs','quotes'),const Divider(height:1,color:line),
      menuRow(Icons.health_and_safety_outlined,'Affordability resources','Official Canadian dental plan resources','resources'),const Divider(height:1,color:line),
      menuRow(Icons.settings_outlined,'Settings & demo data','Reset, clear or copy sample records','settings'),const Divider(height:1,color:line),
      menuRow(Icons.privacy_tip_outlined,'Privacy & data','Storage, deletion and privacy policy','privacy'),const Divider(height:1,color:line),
      menuRow(Icons.info_outline,'About DentaWise','Research, scope and limitations','about')]))]};
  Widget appointmentRow(Appointment a,{bool actions=true}){final date=parseDateKey(a.date);return Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Column(children:[
    Row(children:[Container(width:49,height:52,decoration:BoxDecoration(color:pale,borderRadius:BorderRadius.circular(12)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(date?.day.toString()??'—',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w800,color:teal)),Text(date==null?'Date':months[date.month-1].toUpperCase(),style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:teal))])),
      const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(a.label,style:const TextStyle(fontWeight:FontWeight.w700)),Text(a.member,style:const TextStyle(color:muted,fontSize:12))])),if(a.done)const Icon(Icons.check_circle,color:teal)]),
    if(actions)Wrap(alignment:WrapAlignment.end,children:[TextButton(onPressed:()=>update(()=>putAppointment(a.toggle()),a.done?'Visit reopened.':'Visit complete.'),child:Text(a.done?'Undo':'Mark done')),TextButton(onPressed:()=>editAppointment(a),child:const Text('Edit')),TextButton(onPressed:()=>removeAppointment(a),child:const Text('Remove',style:TextStyle(color:Colors.redAccent)))]),
    const Divider(height:1,color:line)]));}
  List<Widget> appointments(){final items=data.appointments.toList()..sort((a,b)=>a.date.compareTo(b.date));return [heading('Appointments','Keep a personal list of sample dental visits.'),FilledButton.icon(onPressed:()=>editAppointment(),icon:const Icon(Icons.add),label:const Text('Add appointment')),space(),
    for(final done in [false,true])...[card(Column(children:[titleRow(done?'Completed visits':'Planned visits'),if(items.where((a)=>a.done==done).isEmpty)empty('Nothing here yet','Add or update an appointment.')else for(final a in items.where((a)=>a.done==done))appointmentRow(a)])),space()],
    const Text('This demo does not send reminders or book appointments with clinics.',style:TextStyle(color:muted,fontSize:13))];}
  List<Widget> quotes()=>[heading('Compare quotes','Compare written prices for the same dental service.'),FilledButton.icon(onPressed:()=>editQuote(),icon:const Icon(Icons.add),label:const Text('Add quote')),space(),
    if(data.quotes.isEmpty)card(empty('No quotes yet','Add fictional quotes to compare.'))else for(final q in data.quotes)...[card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      titleRow(q.clinic,sub:q.service),space(12),Text(money(q.price),style:const TextStyle(fontSize:28,fontWeight:FontWeight.w800,color:teal)),const Text('Quoted total · CAD',style:TextStyle(color:muted,fontSize:12)),if(q.notes.isNotEmpty)...[space(10),Text(q.notes,style:const TextStyle(color:muted,fontSize:13))],
      space(),FilledButton(onPressed:(){quote.text=q.price.toStringAsFixed(2);eligible.text=quote.text;navigate(2);},child:const Text('Estimate my cost')),Row(mainAxisAlignment:MainAxisAlignment.end,children:[TextButton(onPressed:()=>editQuote(q),child:const Text('Edit')),TextButton(onPressed:()=>removeQuote(q),child:const Text('Remove',style:TextStyle(color:Colors.redAccent)))])])),space()],
    notice('Compare like for like','Verify included procedures, additional fees, exclusions and clinical recommendations. The lowest quote may not be the right choice.')];
  Widget resource(String title,String text,String url)=>card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[titleRow(title),space(8),Text(text,style:const TextStyle(color:muted,height:1.4)),space(12),SelectableText(url,style:const TextStyle(color:teal,fontSize:12)),space(10),FilledButton.icon(onPressed:()async{try{if(await launchUrl(Uri.parse(url),mode:LaunchMode.externalApplication))return;}catch(_){}if(mounted)snack('Could not open the link. Copy it below.');},icon:const Icon(Icons.open_in_new,size:18),label:const Text('Open official website')),space(8),OutlinedButton.icon(onPressed:()async{await Clipboard.setData(ClipboardData(text:url));if(mounted)snack('Official link copied. Open it in your browser.');},icon:const Icon(Icons.copy,size:18),label:const Text('Copy official link'))]));
  List<Widget> resources()=>[heading('Resources','Explore trusted official information and ask your providers.'),resource('Canadian Dental Care Plan','Learn about the federal program directly from Canada.ca. DentaWise does not determine eligibility.','https://www.canada.ca/en/services/benefits/dental/dental-care-plan.html'),space(),resource('Eligibility criteria','Check current eligibility directly. Running out of a private plan does not automatically establish eligibility.','https://www.canada.ca/en/services/benefits/dental/dental-care-plan/qualify.html'),space(),notice('Talk to your insurer','Confirm current balance, eligible fees and preauthorization. Ask your dentist for a written itemized estimate.')];
  List<Widget> settings()=>[heading('Settings & demo data','Manage fictional data kept on this device.'),notice('Sample information only','Local preferences are not encrypted health-record storage. Do not enter real names, policy IDs or personal medical details.',warning:true),space(),
    card(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[titleRow('Your workspace'),space(),OutlinedButton.icon(onPressed:()async{await Clipboard.setData(ClipboardData(text:const JsonEncoder.withIndent('  ').convert(data.toJson())));if(mounted)snack('Sample JSON copied to clipboard.');},icon:const Icon(Icons.copy),label:const Text('Copy demo JSON')),space(8),
      OutlinedButton(onPressed:()async{if(await confirm('Reset demo?','Replace the current sample entries with the original fictional records.') && mounted)update((){data=Workspace.demo();selectedPlan='p1';expenseFilter='all';rate.text='80';},'Demo restored.');},child:const Text('Reset demo data')),
      space(8),TextButton(onPressed:()async{if(await confirm('Clear sample records?','All records in this local workspace will be removed.') && mounted)update((){data=Workspace.empty();selectedPlan='none';expenseFilter='all';rate.text='0';},'Workspace cleared.');},child:const Text('Clear all sample data',style:TextStyle(color:Colors.redAccent)))]))];
  List<Widget> privacy()=>[heading('Privacy & data','Your choices and how this prototype handles information.'),card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[titleRow('On-device only'),space(8),const Text('No DentaWise account, analytics, ads or backend. Private planner numbers stay in memory while the planner is open and are not saved or copied to the sample workspace. Fictional entries stay in app preferences or browser local storage. Web hosting can process technical request information; device, browser and clipboard settings apply. Do not enter real health details or policy identifiers.'),space(14),titleRow('Your controls'),space(8),const Text('Clear sample data in Settings to remove workspace entries. You can also uninstall the mobile app or clear this website’s browser data. Copying JSON uses the system clipboard. External links open in your browser.'),space(12),OutlinedButton(onPressed:openPrivacyPolicy,child:const Text('Open privacy policy')),TextButton(onPressed:()=>navigate(4,destination:'settings'),child:const Text('Manage local data'))]))];
  List<Widget> about()=>[heading('About DentaWise','Research-led dental benefits planning prototype.'),Row(children:[Expanded(child:smallStat('Interviews','5',Icons.groups_outlined)),const SizedBox(width:10),Expanded(child:smallStat('Cost barrier','4/5',Icons.trending_up))]),space(),card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[titleRow('Research insight'),space(8),const Text('Three of three insured interview participants reported postponing care after their coverage ran out. The five interviews are exploratory, not representative of Canada.'),space(14),titleRow('Scope of this MVP'),space(8),const Text('• Transparent rule-based estimates, not a connected AI model.\n• No live insurance integration or coordination of benefits.\n• No automatic reminders or medical advice.\n• Private numeric planning is temporary and separate from saved fictional records; no shared web/mobile account or secure healthcare backend.',style:TextStyle(height:1.65,color:muted))])),space(),notice('Next validation','Try sample cases, then run usability sessions and verify calculation assumptions against real plan documents before developing secure integrations.')];

  Future<bool> confirm(String title,String msg)async=>Theme.of(context).platform==TargetPlatform.iOS?(await showCupertinoDialog<bool>(context:context,builder:(c)=>CupertinoAlertDialog(title:Text(title),content:Text(msg),actions:[CupertinoDialogAction(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),CupertinoDialogAction(isDestructiveAction:true,onPressed:()=>Navigator.pop(c,true),child:const Text('Confirm'))]))??false):await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(title),content:Text(msg),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Confirm'))]))??false;
  void putAppointment(Appointment a){data.appointments.removeWhere((x)=>x.id==a.id);data.appointments.add(a);}
  Future<void> removePlan(Plan p)async{if(data.expenses.any((e)=>e.planId==p.id)){snack('Remove or reassign this plan’s expenses first.');return;}if(await confirm('Remove benefit plan?','This deletes the sample plan from your local workspace.') && mounted)update((){data.plans.removeWhere((x)=>x.id==p.id);if(selectedPlan==p.id){selectedPlan='none';rate.text='0';deductible.text='0';}if(expenseFilter==p.id)expenseFilter='all';},'Plan removed.');}
  Future<void> removeExpense(Expense e)async{if(await confirm('Remove expense?','Its reimbursement will no longer count toward the benefit balance.') && mounted)update(()=>data.expenses.removeWhere((x)=>x.id==e.id),'Expense removed.');}
  Future<void> removeAppointment(Appointment a)async{if(await confirm('Remove appointment?','This removes the sample appointment.') && mounted)update(()=>data.appointments.removeWhere((x)=>x.id==a.id),'Appointment removed.');}
  Future<void> removeQuote(Quote q)async{if(await confirm('Remove quote?','This removes the sample quote.') && mounted)update(()=>data.quotes.removeWhere((x)=>x.id==q.id),'Quote removed.');}

  Future<void> editPlan([Plan? old,bool renew=false])async{
    final today=DateTime.now();
    final dates=data.expenses.where((e)=>e.planId==old?.id && parseDateKey(e.date)!=null).map((e)=>e.date).toList()..sort();
    final start=renew?(old?.renewal??dateKey(today)):(old?.periodStart.isNotEmpty==true?old!.periodStart:(dates.isEmpty?dateKey(today):dates.first));
    final renewalStart=parseDateKey(start)??today;
    final nextYear=dateKey(DateTime(renewalStart.year+1,renewalStart.month,renewalStart.day));
    final form=DemoForm(title:renew?'Start benefit period':(old==null?'Add benefit plan':'Edit benefit plan'),fields:[
      FieldSpec('member','Member alias',old?.member??''),FieldSpec('provider','Plan label',old?.provider??''),
      FieldSpec('maximum','Annual maximum (CAD)',old?.maximum.toString()??'1500',numeric:true),
      FieldSpec('used','Starting benefits used (CAD)',renew?'0':(old?.startingUsed.toString()??'0'),numeric:true),
      FieldSpec('rate','Estimated default rate (%)',old?.rate.toString()??'80',numeric:true),
      FieldSpec('periodStart','Benefit period start',start,date:true),
      FieldSpec('renewal','Renewal date',renew?nextYear:(old?.renewal??dateKey(today.add(const Duration(days:90)))),date:true),
    ],validate:(v){if(parsed(v['rate']!)>100)return 'Rate must be between 0 and 100.';if(v['periodStart']!.compareTo(v['renewal']!)>=0)return 'Renewal must be after the benefit period start.';final existing=data.expenses.where((e)=>e.planId==old?.id&&parseDateKey(e.date)!=null&&e.date.compareTo(v['periodStart']!)>=0&&e.date.compareTo(v['renewal']!)<0).fold<double>(0,(a,e)=>a+e.paid);if(parsed(v['used']!)+existing>parsed(v['maximum']!)+0.001)return 'Starting usage and reimbursements cannot exceed annual maximum.';return null;});
    final v=await showForm(form);if(v==null||!mounted)return;
    final p=Plan(id:old?.id??newId(),member:v['member']!,provider:v['provider']!,maximum:parsed(v['maximum']!),startingUsed:parsed(v['used']!),rate:parsed(v['rate']!),renewal:v['renewal']!,periodStart:v['periodStart']!);
    update((){final index=data.plans.indexWhere((x)=>x.id==p.id);if(index>=0){data.plans[index]=p;}else{data.plans.add(p);if(data.plans.length==1&&selectedPlan=='none')selectedPlan=p.id;}if(selectedPlan==p.id){rate.text=displayRate(p.rate);}},'Plan saved.');
  }
  Future<void> editExpense([Expense? old])async{
    final options={'none':'No coverage',for(final p in data.plans)p.id:p.member};
    final form=DemoForm(title:old==null?'Add dental expense':'Edit dental expense',fields:[
      FieldSpec('service','Sample service label',old?.service??''),FieldSpec('plan','Benefit plan',old?.planId??(data.plans.isEmpty?'none':data.plans.first.id),options:options),
      FieldSpec('date','Expense date',old?.date??dateKey(DateTime.now()),date:true),
      FieldSpec('invoice','Invoice (CAD)',old?.invoice.toString()??'0',numeric:true),FieldSpec('paid','Insurer actually paid (CAD)',old?.paid.toString()??'0',numeric:true),
    ],validate:(v){final paid=parsed(v['paid']!),invoice=parsed(v['invoice']!);if(paid>invoice)return 'Payment cannot exceed the invoice.';final p=data.plan(v['plan']!);if(p==null&&paid!=0)return 'Choose a benefit plan or enter zero reimbursement.';if(p!=null&&p.includesDate(v['date']!)&&paid>p.left(data.expenses.where((e)=>e.id!=old?.id).toList())+0.001)return 'Payment exceeds recorded remaining benefit.';return null;});
    final v=await showForm(form);if(v==null||!mounted)return;final e=Expense(id:old?.id??newId(),planId:v['plan']!,service:v['service']!,date:v['date']!,invoice:parsed(v['invoice']!),paid:parsed(v['paid']!));
    update((){data.expenses.removeWhere((x)=>x.id==e.id);data.expenses.add(e);},data.plan(e.planId)?.includesDate(e.date)==false?'Historical expense saved; outside the tracked benefit period.':'Expense saved.');
  }
  Future<void> editAppointment([Appointment? old])async{
    final v=await showForm(DemoForm(title:old==null?'Add appointment':'Edit appointment',fields:[
      FieldSpec('member','Member alias',old?.member??(data.plans.isEmpty?'Sample member':data.plans.first.member)),
      FieldSpec('label','Appointment label',old?.label??''),FieldSpec('date','Date',old?.date??dateKey(DateTime.now().add(const Duration(days:7))),date:true),
    ]));if(v==null||!mounted)return;final a=Appointment(id:old?.id??newId(),member:v['member']!,label:v['label']!,date:v['date']!,done:old?.done??false);
    update(()=>putAppointment(a),'Appointment saved.');
  }
  Future<void> editQuote([Quote? old])async{
    final v=await showForm(DemoForm(title:old==null?'Add quote':'Edit quote',fields:[
      FieldSpec('clinic','Sample clinic label',old?.clinic??''),FieldSpec('service','Service',old?.service??''),
      FieldSpec('price','Quoted total (CAD)',old?.price.toString()??'0',numeric:true),FieldSpec('notes','Notes (optional)',old?.notes??'',required:false),
    ]));if(v==null||!mounted)return;final q=Quote(id:old?.id??newId(),clinic:v['clinic']!,service:v['service']!,price:parsed(v['price']!),notes:v['notes']!);
    update((){data.quotes.removeWhere((x)=>x.id==q.id);data.quotes.add(q);},'Quote saved.');
  }
  Future<Map<String,String>?> showForm(DemoForm form)=>showModalBottomSheet<Map<String,String>>(context:context,isScrollControlled:true,useSafeArea:true,showDragHandle:true,builder:(_)=>form);
}


/// Temporary numeric-only planning. Nothing entered on this route is sent to
/// WorkspaceStorage, exported, logged, or copied to the sample workspace.
class _Scenario {
  final quote=TextEditingController(), eligible=TextEditingController(),
    maximum=TextEditingController(), used=TextEditingController(),
    rate=TextEditingController(), deductible=TextEditingController();
  bool insured=true;
  Iterable<TextEditingController> get fields=>[quote,eligible,maximum,used,rate,deductible];
  bool get complete=>validMoney(quote.text)&&(!insured||
    [eligible,maximum,used,rate,deductible].every((c)=>validMoney(c.text))&&
    parsed(eligible.text)<=parsed(quote.text)&&parsed(used.text)<=parsed(maximum.text)&&parsed(rate.text)<=100);
  double get available=>insured?cents(parsed(maximum.text)-parsed(used.text)):0;
  Estimate? get estimate=>!complete?null:Estimate.calculate(quote:parsed(quote.text),
    eligible:insured?parsed(eligible.text):0,rate:insured?parsed(rate.text):0,
    deductible:insured?parsed(deductible.text):0,balance:available);
  void clear(){for(final f in fields){f.clear();}insured=true;}
  void dispose(){for(final f in fields){f.dispose();}}
}

class PrivatePlannerPage extends StatefulWidget {
  const PrivatePlannerPage({super.key});
  @override State<PrivatePlannerPage> createState()=>_PrivatePlannerPageState();
}
class _PrivatePlannerPageState extends State<PrivatePlannerPage> {
  final scenarios=[_Scenario(),_Scenario()];
  int selected=0;
  @override void dispose(){for(final s in scenarios){s.dispose();}super.dispose();}
  Widget block(Widget child,{Color color=Colors.white})=>Container(
    width:double.infinity,padding:const EdgeInsets.all(18),
    decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(20),border:Border.all(color:color==Colors.white?line:color)),child:child);
  Widget field(TextEditingController c,String label,{String? helper})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(
    key:ObjectKey(c),controller:c,keyboardType:const TextInputType.numberWithOptions(decimal:true),autocorrect:false,enableSuggestions:false,
    decoration:InputDecoration(labelText:label,helperText:helper,helperMaxLines:3),onChanged:(_)=>setState((){})));
  Widget resultLine(String label,double value)=>Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(
    crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:Text(label,style:const TextStyle(color:Color(0xFFC5E3DE)))),const SizedBox(width:12),
    Flexible(child:Text(money(value),textAlign:TextAlign.right,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700)))]));
  @override Widget build(BuildContext context){
    final s=scenarios[selected], e=s.estimate, a=scenarios[0].estimate, b=scenarios[1].estimate;
    return Scaffold(appBar:AppBar(title:const Text('Private planner')),body:SafeArea(top:false,child:Center(
      child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:680),child:ListView(padding:const EdgeInsets.fromLTRB(18,12,18,28),children:[
        Text('Plan before you book',style:Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height:8),const Text('Estimate dental costs in CAD using your own confirmed numbers. No account, names, policy IDs or medical records.',style:TextStyle(color:muted,height:1.4)),
        const SizedBox(height:14),block(const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.lock_outline,color:teal),SizedBox(width:10),Expanded(child:Text('Numbers are temporary and discarded when you leave this planner. They are not saved to the app or sent to DentaWise.',style:TextStyle(color:dark,height:1.4)))]),color:pale),
        const SizedBox(height:16),
        Text('Compare independent scenarios',style:Theme.of(context).textTheme.titleLarge),
        const SizedBox(height:6),const Text('Try two written quotes or benefit assumptions. Do not combine two insurer payments.',style:TextStyle(color:muted)),
        const SizedBox(height:12),
        Row(children:[for(int i=0;i<2;i++)...[
          if(i>0)const SizedBox(width:10),
          Expanded(child:selected==i?FilledButton(onPressed:()=>setState(()=>selected=i),child:Text('Scenario ${i==0?'A':'B'}')):OutlinedButton(onPressed:()=>setState(()=>selected=i),child:Text('Scenario ${i==0?'A':'B'}'))),
        ]]),
        const SizedBox(height:14),block(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Use insurance assumptions'),value:s.insured,onChanged:(v)=>setState(()=>s.insured=v)),
          field(s.quote,'Quote (CAD)',helper:'Total written price.'),
          if(s.insured)...[
            field(s.eligible,'Eligible fee (CAD)',helper:'Ask your insurer which portion is eligible.'),
            field(s.maximum,'Annual benefit maximum (CAD)'),
            field(s.used,'Benefits already used (CAD)',helper:'Use the amount for your insurer’s current benefit period.'),
            field(s.rate,'Coverage rate (%)'),
            field(s.deductible,'Remaining deductible (CAD)'),
          ],
          if(e==null)const Text('Enter valid amounts (up to 2 decimal places), eligible fee no greater than quote, used benefits no greater than the maximum, and a rate from 0–100%.',style:TextStyle(color:muted,fontSize:13,height:1.4)),
          if(s.insured&&validMoney(s.maximum.text)&&validMoney(s.used.text)&&parsed(s.used.text)<=parsed(s.maximum.text))
            Text('Available before treatment: ${money(s.available)}',style:const TextStyle(color:teal,fontWeight:FontWeight.w700)),
        ])),const SizedBox(height:14),
        if(e!=null)...[block(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('Estimated out-of-pocket',style:TextStyle(color:Color(0xFFC5E3DE),fontWeight:FontWeight.w700,fontSize:16)),
          const SizedBox(height:8),FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Text(money(e.outOfPocket),style:const TextStyle(color:Colors.white,fontSize:42,fontWeight:FontWeight.w800))),
          resultLine('Estimated insurer payment',e.paid),resultLine('Estimated remaining benefits',e.remaining),
          if(e.limited)const Text('The entered remaining balance limits the estimated payment.',style:TextStyle(color:Color(0xFFC5E3DE),fontSize:13)),
        ]),color:dark),const SizedBox(height:14)],
        if(a!=null&&b!=null)...[block(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('Scenario comparison',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
          Text('Scenario A · ${money(a.outOfPocket)}'),Text('Scenario B · ${money(b.outOfPocket)}'),
          const SizedBox(height:6),Text('Difference · ${money((a.outOfPocket-b.outOfPocket).abs())}',style:const TextStyle(color:teal,fontWeight:FontWeight.w700)),
          const SizedBox(height:6),const Text('Compare the same service and confirm inclusion, exclusions and fees. These estimates are independent, not combined.'),
        ])),const SizedBox(height:14)],
        block(const Text('Planning estimate only. Confirm eligible fees, benefit period, deductible, exclusions, limits and preauthorization with your insurer. Do not delay necessary care based solely on an estimate.',style:TextStyle(color:muted,height:1.5))),
        const SizedBox(height:14),OutlinedButton.icon(onPressed:(){setState((){for(final x in scenarios){x.clear();}selected=0;});},icon:const Icon(Icons.delete_outline),label:const Text('Clear both scenarios')),
      ])))));}
}

class FieldSpec{
  final String key,label,initial;
  final bool numeric,date,required;
  final Map<String,String>? options;
  const FieldSpec(this.key,this.label,this.initial,{this.numeric=false,this.date=false,this.required=true,this.options});
}
class DemoForm extends StatefulWidget{
  final String title;
  final List<FieldSpec> fields;
  final String? Function(Map<String,String>)? validate;
  const DemoForm({super.key,required this.title,required this.fields,this.validate});
  @override State<DemoForm> createState()=>_DemoFormState();
}
class _DemoFormState extends State<DemoForm>{
  final formKey=GlobalKey<FormState>();late Map<String,TextEditingController> controllers;
  String? error;
  bool attemptedSubmit=false;
  @override void initState(){super.initState();controllers={for(final f in widget.fields)f.key:TextEditingController(text:f.initial)};}
  @override void dispose(){for(final c in controllers.values){c.dispose();}super.dispose();}
  Future<void> pick(FieldSpec f)async{
    final c=controllers[f.key]!,initial=parseDateKey(c.text)??DateTime.now(),min=DateTime(2000),max=DateTime(2100,12,31);
    final d=await showDatePicker(context:context,initialDate:initial.isBefore(min)?min:initial.isAfter(max)?max:initial,firstDate:min,lastDate:max);
    if(d!=null&&mounted){setState(()=>c.text=dateKey(d));refreshError();}
  }
  Map<String,String> values()=>{for(final entry in controllers.entries)entry.key:entry.value.text.trim()};
  // After an unsuccessful submission, keep cross-field feedback in sync with edits.
  void refreshError(){
    if(!attemptedSubmit)return;
    final current=values();
    // Cross-field checks only run on valid individual input; Save always
    // performs the required-field and numeric/date checks as well.
    final valid=widget.fields.every((f){
      final value=current[f.key]!;
      return (!f.required||value.isNotEmpty)
        && (!f.numeric||validMoney(value))
        && (!f.date||parseDateKey(value)!=null)
        && (f.options==null||f.options!.containsKey(value));
    });
    final result=valid?widget.validate?.call(current):null;
    if(result!=error)setState(()=>error=result);
  }
  void submit(){attemptedSubmit=true;if(!formKey.currentState!.validate())return;final submitted=values();final result=widget.validate?.call(submitted);if(result!=null){setState(()=>error=result);return;}Navigator.pop(context,submitted);}
  @override Widget build(BuildContext context)=>Padding(padding:EdgeInsets.only(bottom:MediaQuery.viewInsetsOf(context).bottom),child:SingleChildScrollView(padding:const EdgeInsets.fromLTRB(22,4,22,22),child:Form(key:formKey,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Text(widget.title,style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:6),const Text('Use sample information only.',style:TextStyle(color:muted,fontSize:13)),const SizedBox(height:17),
    for(final f in widget.fields)...[
      if(f.options!=null)DropdownButtonFormField<String>(initialValue:f.options!.containsKey(controllers[f.key]!.text)?controllers[f.key]!.text:f.options!.keys.first,isExpanded:true,decoration:InputDecoration(labelText:f.label),items:[for(final e in f.options!.entries)DropdownMenuItem(value:e.key,child:Text(e.value,overflow:TextOverflow.ellipsis))],onChanged:(v){controllers[f.key]!.text=v??f.options!.keys.first;refreshError();})
      else TextFormField(controller:controllers[f.key],onChanged:(_)=>refreshError(),readOnly:f.date,onTap:f.date?()=>pick(f):null,maxLength:f.numeric||f.date?null:120,keyboardType:f.numeric?const TextInputType.numberWithOptions(decimal:true):TextInputType.text,
        decoration:InputDecoration(labelText:f.label,counterText:'',suffixIcon:f.date?const Icon(Icons.calendar_today_outlined):null),validator:(v){final value=v?.trim()??'';if(f.required&&value.isEmpty)return 'Required';if(f.numeric&&!validMoney(value))return 'Enter a valid non-negative amount';if(f.date&&parseDateKey(value)==null)return 'Choose a valid date';return null;}),
      const SizedBox(height:13)],
    if(error!=null)...[Text(error!,style:const TextStyle(color:Colors.redAccent,fontSize:13)),const SizedBox(height:10)],
    FilledButton(onPressed:submit,child:const Text('Save')),TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Cancel')),
  ]))));
}
