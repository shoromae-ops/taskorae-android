import 'dart:async';
import 'package:flutter/material.dart';
import 'core/api.dart';

const brand = Color(0xFFEF0E0E);
void main() => runApp(const TaskoraeApp());

class TaskoraeApp extends StatelessWidget {
  const TaskoraeApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(title:'Taskorae', debugShowCheckedModeBanner:false, theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:brand),useMaterial3:true,scaffoldBackgroundColor:const Color(0xFFF6F7F9),appBarTheme:const AppBarTheme(backgroundColor:Colors.white,foregroundColor:Color(0xFF151515),elevation:0)),home:const BootPage());
}

class BootPage extends StatefulWidget { const BootPage({super.key}); @override State<BootPage> createState()=>_BootPageState(); }
class _BootPageState extends State<BootPage>{bool ready=false,logged=false; @override void initState(){super.initState();_init();} Future<void> _init() async {logged=await TaskoraeApi.instance.hasToken();if(logged){try{await TaskoraeApi.instance.getMap('/me');}catch(_){logged=false;await TaskoraeApi.instance.logout();}}if(mounted)setState(()=>ready=true);} @override Widget build(BuildContext c)=>!ready?const Scaffold(body:Center(child:CircularProgressIndicator())):logged?const HomeShell():const LoginPage();}

class LoginPage extends StatefulWidget {const LoginPage({super.key});@override State<LoginPage> createState()=>_LoginPageState();}
class _LoginPageState extends State<LoginPage>{final url=TextEditingController(text:'https://taskorae.com');final user=TextEditingController();final pass=TextEditingController();bool busy=false,hide=true;String? error;Future<void> submit()async{setState(() { busy=true; error=null; });try{await TaskoraeApi.instance.login(url.text,user.text.trim(),pass.text);if(mounted)Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const HomeShell()));}catch(e){setState(()=>error=e.toString().replaceFirst('DioException [bad response]:',''));}finally{if(mounted)setState(()=>busy=false);}}@override Widget build(BuildContext c)=>Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(26),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Container(width:72,height:72,alignment:Alignment.center,decoration:BoxDecoration(color:brand,borderRadius:BorderRadius.circular(20)),child:const Text('T',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:42))),const SizedBox(height:24),const Text('Welcome to Taskorae',style:TextStyle(fontSize:27,fontWeight:FontWeight.w800)),const SizedBox(height:6),const Text('Sign in to your company workspace.'),const SizedBox(height:28),TextField(controller:url,keyboardType:TextInputType.url,decoration:const InputDecoration(labelText:'Taskorae website',prefixIcon:Icon(Icons.language),border:OutlineInputBorder())),const SizedBox(height:14),TextField(controller:user,decoration:const InputDecoration(labelText:'Email or username',prefixIcon:Icon(Icons.person_outline),border:OutlineInputBorder())),const SizedBox(height:14),TextField(controller:pass,obscureText:hide,decoration:InputDecoration(labelText:'Password',prefixIcon:const Icon(Icons.lock_outline),border:const OutlineInputBorder(),suffixIcon:IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility:Icons.visibility_off)))),if(error!=null)Padding(padding:const EdgeInsets.only(top:12),child:Text(error!,style:const TextStyle(color:Colors.red))),const SizedBox(height:22),FilledButton(style:FilledButton.styleFrom(backgroundColor:brand,padding:const EdgeInsets.all(16)),onPressed:busy?null:submit,child:busy?const SizedBox(height:20,width:20,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)):const Text('Sign in')),const SizedBox(height:16),const Text('Your administrator must create your staff account and grant mobile access through your Taskorae workspace.',textAlign:TextAlign.center,style:TextStyle(color:Colors.black54,fontSize:12))]))))));}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  Map<String,dynamic>? me;
  Timer? presenceTimer;
  @override void initState() {
    super.initState();
    TaskoraeApi.instance.getMap('/me').then((v) { if (mounted) setState(() => me=v); }).catchError((_) {});
    _heartbeat();
    presenceTimer=Timer.periodic(const Duration(seconds:45),(_)=>_heartbeat());
  }
  Future<void> _heartbeat() async { try { await TaskoraeApi.instance.updatePresence('available',sipRegistered:false); } catch (_) {} }
  @override void dispose(){presenceTimer?.cancel();super.dispose();}
  void openModule(String title, String path) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => ModuleListPage(title:title,path:path)));
  }
  @override Widget build(BuildContext context) {
    final pages = <Widget>[
      const CommunicationsHomePage(),
      const InternalChatsPage(),
      const CustomersPage(),
      const JobsPage(),
      const MorePage(),
    ];
    return Scaffold(
      appBar: AppBar(
        leading: Builder(builder: (ctx) => IconButton(icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(ctx).openDrawer())),
        title: Row(children: [Container(width:30,height:30,decoration:BoxDecoration(color:brand,borderRadius:BorderRadius.circular(8)),child:const Icon(Icons.bolt,color:Colors.white,size:20)),const SizedBox(width:9),const Text('Taskorae',style:TextStyle(fontWeight:FontWeight.w800))]),
        actions: [IconButton(tooltip:'Notifications',onPressed:()=>openModule('Notifications','/notifications'),icon:const Icon(Icons.notifications_none)), if(me!=null) Padding(padding:const EdgeInsets.only(right:10),child:Center(child:Text((me!['user']?['name']??'').toString(),style:const TextStyle(fontSize:11,color:Colors.black54))))],
      ),
      drawer: Drawer(child: SafeArea(child: ListView(padding:EdgeInsets.zero,children:[
        Container(color:const Color(0xFF171717),padding:const EdgeInsets.all(20),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.bolt,color:brand,size:34),SizedBox(height:8),Text('TASKORAE',style:TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.w900)),Text('Business workspace',style:TextStyle(color:Colors.white70,fontSize:12))])),
        _drawerHeader('COMMUNICATIONS'),
        _drawerItem(Icons.dialpad,'Dialer',(){Navigator.pop(context);setState(()=>index=0);}),
        _drawerItem(Icons.forum_outlined,'Customer chats',()=>openModule('Customer conversations','/conversations')),
        _drawerItem(Icons.chat_bubble_outline,'Internal staff chats',(){Navigator.pop(context);setState(()=>index=1);}),
        _drawerItem(Icons.email_outlined,'Email Centre',()=>openModule('Email Centre','/conversations')),
        _drawerItem(Icons.people_outline,'Staff extensions',()=>openModule('Staff extensions','/staff-presence')),
        const Divider(),_drawerHeader('BUSINESS'),
        _drawerItem(Icons.dashboard_outlined,'Dashboard',()=>openModule('Dashboard','/dashboard')),
        _drawerItem(Icons.people_alt_outlined,'CRM & customers',()=>openModule('Customers','/customers')),
        _drawerItem(Icons.assignment_outlined,'Tickets & repairs',()=>openModule('Jobs & repairs','/jobs')),
        _drawerItem(Icons.request_quote_outlined,'Quotations & invoices',()=>openModule('Documents','/documents')),
        _drawerItem(Icons.inventory_2_outlined,'Inventory',()=>openModule('Inventory','/products')),
        _drawerItem(Icons.payments_outlined,'Finance',()=>openModule('Finance','/documents')),
        const Divider(),_drawerHeader('ACCOUNT'),
        _drawerItem(Icons.settings_outlined,'Settings',()=>openModule('Settings','/me')),
        _drawerItem(Icons.logout,'Sign out',()async{Navigator.pop(context);await TaskoraeApi.instance.logout();if(context.mounted)Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>const LoginPage()),(_)=>false);}),
      ]))),
      body: pages[index],
      bottomNavigationBar: NavigationBar(selectedIndex:index,onDestinationSelected:(v)=>setState(()=>index=v),destinations:const[
        NavigationDestination(icon:Icon(Icons.dialpad),selectedIcon:Icon(Icons.dialpad),label:'Phone'),
        NavigationDestination(icon:Icon(Icons.chat_bubble_outline),selectedIcon:Icon(Icons.chat),label:'Chats'),
        NavigationDestination(icon:Icon(Icons.people_outline),selectedIcon:Icon(Icons.people),label:'CRM'),
        NavigationDestination(icon:Icon(Icons.build_outlined),selectedIcon:Icon(Icons.build),label:'Repairs'),
        NavigationDestination(icon:Icon(Icons.apps_outlined),selectedIcon:Icon(Icons.apps),label:'More'),
      ]),
    );
  }
  Widget _drawerHeader(String t)=>Padding(padding:const EdgeInsets.fromLTRB(16,16,16,6),child:Text(t,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w800,color:Colors.black45,letterSpacing:1)));
  Widget _drawerItem(IconData icon,String label,VoidCallback action)=>ListTile(dense:true,leading:Icon(icon,size:21),title:Text(label,style:const TextStyle(fontSize:14)),onTap:action);
}

class CommunicationsHomePage extends StatefulWidget {
  const CommunicationsHomePage({super.key});
  @override State<CommunicationsHomePage> createState()=>_CommunicationsHomePageState();
}
class _CommunicationsHomePageState extends State<CommunicationsHomePage> {
  final number=TextEditingController();
  bool showStaff=true;
  bool showCustomerChats=true;
  bool showInternalChats=true;
  List<dynamic> staff=[];
  bool staffLoading=true;
  @override void initState(){super.initState();loadStaff();}
  Future<void> loadStaff() async { try { final v=await TaskoraeApi.instance.getStaff(); if(mounted)setState(()=>staff=v); } catch (_) {} if(mounted)setState(()=>staffLoading=false); }
  @override void dispose(){number.dispose();super.dispose();}
  void key(String v){setState(()=>number.text+=v);}
  void call(){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Mobile SIP calling is not connected yet. The PBX mobile integration must be completed first.')));}
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(14,8,14,20),children:[
    Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('STAFF EXTENSIONS',style:TextStyle(fontSize:11,fontWeight:FontWeight.w800,letterSpacing:1,color:Colors.black54)),TextButton(onPressed:()=>setState(()=>showStaff=!showStaff),child:Text(showStaff?'Hide':'Show'))]),
    if(showStaff) Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(15),border:Border.all(color:const Color(0xFFE8E9EC))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[const Icon(Icons.people_alt_outlined,size:17,color:brand),const SizedBox(width:6),const Expanded(child:Text('Company phone extensions',style:TextStyle(fontWeight:FontWeight.w700,fontSize:13))),Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),decoration:BoxDecoration(color:const Color(0xFFFFF2F2),borderRadius:BorderRadius.circular(20)),child:const Text('Presence not connected',style:TextStyle(color:brand,fontSize:9,fontWeight:FontWeight.w700)))]),
      const SizedBox(height:9),
      if(staffLoading) const LinearProgressIndicator(minHeight:2)
      else if(staff.isEmpty) const Text('No staff members are available in this workspace.',style:TextStyle(color:Colors.black54,fontSize:11))
      else Wrap(spacing:7,runSpacing:7,children:staff.map((raw){final s=Map<String,dynamic>.from(raw);final status='${s['availability']??'offline'}';final color=status=='available'?const Color(0xFF16A34A):status=='busy'?const Color(0xFFEAB308):status=='away'?Colors.blueGrey:Colors.grey;return Container(width:78,padding:const EdgeInsets.all(7),decoration:BoxDecoration(color:const Color(0xFFF7F7F8),borderRadius:BorderRadius.circular(10),border:Border.all(color:const Color(0xFFE7E7E9))),child:Column(children:[CircleAvatar(radius:12,backgroundColor:color.withOpacity(.14),child:Icon(Icons.person,size:14,color:color)),const SizedBox(height:4),Text('${s['name']??'Staff'}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700)),Text('Ext. ${s['extension']??'—'}',style:const TextStyle(fontSize:9,color:Colors.black54)),Text((s['sip_registered']==true)?status:(status=='offline'?'offline':'app online'),style:TextStyle(fontSize:9,color:color,fontWeight:FontWeight.w700)),IconButton(visualDensity:VisualDensity.compact,padding:EdgeInsets.zero,constraints:const BoxConstraints.tightFor(width:25,height:25),onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('SIP mobile calling is not yet connected.'))),icon:const Icon(Icons.call,size:14,color:brand))]));}).toList()),
      Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:loadStaff,icon:const Icon(Icons.refresh,size:14),label:const Text('Refresh staff',style:TextStyle(fontSize:10)))),
    ])),
    const SizedBox(height:15),
    Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF191919),borderRadius:BorderRadius.circular(20)),child:Column(children:[
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('PHONE DIALER',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:12,letterSpacing:1)),Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:const Color(0xFF353535),borderRadius:BorderRadius.circular(20)),child:const Text('PBX not connected',style:TextStyle(color:Colors.white70,fontSize:10)))]),
      const SizedBox(height:15),TextField(controller:number,keyboardType:TextInputType.phone,style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w600,letterSpacing:1),textAlign:TextAlign.center,decoration:InputDecoration(hintText:'Enter number',hintStyle:TextStyle(color:Colors.white.withOpacity(.35)),filled:true,fillColor:const Color(0xFF303030),border:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:BorderSide.none),suffixIcon:IconButton(onPressed:()=>setState(()=>number.clear()),icon:const Icon(Icons.backspace_outlined,color:Colors.white70)))),
      const SizedBox(height:14),GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:3,childAspectRatio:1.55,mainAxisSpacing:7,crossAxisSpacing:9,children:[for(final d in ['1','2','3','4','5','6','7','8','9','*','0','#'])Material(color:const Color(0xFF343434),borderRadius:BorderRadius.circular(11),child:InkWell(borderRadius:BorderRadius.circular(11),onTap:()=>key(d),child:Center(child:Text(d,style:const TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w500))))) ]),
      const SizedBox(height:14),SizedBox(width:64,height:58,child:FilledButton(style:FilledButton.styleFrom(backgroundColor:const Color(0xFF16A34A),shape:const CircleBorder()),onPressed:call,child:const Icon(Icons.call,color:Colors.white,size:27))),
      const SizedBox(height:6),const Text('Calls to customers and colleagues will use your assigned SIP extension.',style:TextStyle(color:Colors.white60,fontSize:10),textAlign:TextAlign.center),
    ])),
    const SizedBox(height:17),
    _section('INCOMING CUSTOMER CHATS',showCustomerChats,()=>setState(()=>showCustomerChats=!showCustomerChats),Icons.support_agent,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ModuleListPage(title:'Customer conversations',path:'/conversations'))),
      showCustomerChats?const _EmptyCommunicationTile(icon:Icons.mark_chat_unread_outlined,title:'Customer chat connection pending',subtitle:'Website chat inbox will appear here when the mobile conversations API is added.'):null),
    const SizedBox(height:10),
    _section('INTERNAL STAFF CHATS',showInternalChats,()=>setState(()=>showInternalChats=!showInternalChats),Icons.groups,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const InternalChatsPage())),
      showInternalChats?const _EmptyCommunicationTile(icon:Icons.forum_outlined,title:'Private staff messaging',subtitle:'One-to-one messages, department groups, photos, voice notes and shared Taskorae records will be supported here.'):null),
  ]);
  Widget _section(String title,bool expanded,VoidCallback toggle,IconData icon,VoidCallback open,Widget? child)=>Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(15),border:Border.all(color:const Color(0xFFE8E9EC))),child:Column(children:[Row(children:[Icon(icon,color:brand,size:19),const SizedBox(width:7),Expanded(child:Text(title,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,letterSpacing:.5))),IconButton(visualDensity:VisualDensity.compact,onPressed:open,icon:const Icon(Icons.open_in_new,size:17)),IconButton(visualDensity:VisualDensity.compact,onPressed:toggle,icon:Icon(expanded?Icons.expand_less:Icons.expand_more))]),if(child!=null)child]));
}

class _EmptyCommunicationTile extends StatelessWidget {
  final IconData icon; final String title,subtitle;
  const _EmptyCommunicationTile({required this.icon,required this.title,required this.subtitle});
  @override Widget build(BuildContext context)=>Container(width:double.infinity,padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:const Color(0xFFF7F7F8),borderRadius:BorderRadius.circular(11)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:Colors.black45,size:22),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w700,fontSize:12)),const SizedBox(height:3),Text(subtitle,style:const TextStyle(color:Colors.black54,fontSize:11))]))]));
}

class InternalChatsPage extends StatefulWidget {
  const InternalChatsPage({super.key});
  @override State<InternalChatsPage> createState()=>_InternalChatsPageState();
}
class _InternalChatsPageState extends State<InternalChatsPage> {
  List<dynamic> threads=[]; bool loading=true; String? error; int myUserId=0;
  Timer? refreshTimer;
  @override void initState(){super.initState();load();loadMe();refreshTimer=Timer.periodic(const Duration(seconds:15),(_)=>load());}
  Future<void> loadMe() async {try{final m=await TaskoraeApi.instance.getMap('/me');myUserId=int.tryParse('${m['user']?['id']}')??0;}catch(_){}}
  @override void dispose(){refreshTimer?.cancel();super.dispose();}
  Future<void> load() async { try { final v=await TaskoraeApi.instance.getStaffThreads(); if(mounted)setState(()=>threads=v); } catch(e){if(mounted)setState(()=>error=e.toString());} if(mounted)setState(()=>loading=false); }
  Future<void> newChat() async {
    List<dynamic> staff=[]; try { staff=await TaskoraeApi.instance.getStaff(); } catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));return;}
    if(!mounted)return; await loadMe(); final selected=<int>{}; String title='';
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Start staff chat'),
          content: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Group name (optional)'),
                  onChanged: (v) => title = v,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 260,
                  child: ListView(
                    children: staff
                        .where((raw) =>
                            (int.tryParse('${(raw as Map)['user_id']}') ?? 0) != myUserId)
                        .map((raw) {
                      final s = Map<String, dynamic>.from(raw);
                      final id = int.tryParse('${s['user_id']}') ?? 0;
                      return CheckboxListTile(
                        dense: true,
                        value: selected.contains(id),
                        title: Text('${s['name'] ?? 'Staff'}'),
                        subtitle: Text(
                          'Ext. ${s['extension'] ?? '—'} · ${s['availability'] ?? 'offline'}',
                        ),
                        onChanged: (v) {
                          setDialog(() {
                            if (v == true) {
                              selected.add(id);
                            } else {
                              selected.remove(id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selected.isEmpty ? null : () => Navigator.pop(ctx, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
    if(result!=true)return; try { final isGroup=selected.length>1; final r=await TaskoraeApi.instance.createStaffThread(type:isGroup?'group':'direct',memberIds:selected.toList(),title:title.trim().isEmpty?'Staff group':title.trim()); await load(); final id=int.tryParse('${r['thread_id']}')??0; if(id>0&&mounted)Navigator.push(context,MaterialPageRoute(builder:(_)=>StaffThreadPage(threadId:id,title:isGroup?(title.trim().isEmpty?'Staff group':title.trim()):'Staff chat'))); } catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Internal staff chats'),
        actions: [
          IconButton(onPressed: load, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: brand,
        onPressed: newChat,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!))
              : RefreshIndicator(
                  onRefresh: load,
                  child: threads.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 130),
                            const Icon(Icons.forum_outlined, size: 48, color: Colors.black38),
                            const SizedBox(height: 12),
                            const Center(child: Text('No staff conversations yet')),
                            const Center(
                              child: Text(
                                'Start a private chat or create a group.',
                                style: TextStyle(color: Colors.black54, fontSize: 12),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          itemCount: threads.length,
                          padding: const EdgeInsets.all(12),
                          separatorBuilder: (_, __) => const SizedBox(height: 6),
                          itemBuilder: (ctx, i) {
                            final t = Map<String, dynamic>.from(threads[i]);
                            final id = int.tryParse('${t['id']}') ?? 0;
                            final unread = int.tryParse('${t['unread_count']}') ?? 0;
                            return Card(
                              color: Colors.white,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: brand.withOpacity(.1),
                                  child: Icon(
                                    t['thread_type'] == 'group' ? Icons.groups : Icons.person,
                                    color: brand,
                                  ),
                                ),
                                title: Text(
                                  '${t['title'] ?? (t['thread_type'] == 'group' ? 'Staff group' : (t['peer_name'] ?? 'Direct chat'))}',
                                ),
                                subtitle: Text(
                                  '${t['last_message'] ?? 'No messages yet'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: unread > 0
                                    ? CircleAvatar(
                                        radius: 12,
                                        backgroundColor: brand,
                                        child: Text(
                                          '$unread',
                                          style: const TextStyle(color: Colors.white, fontSize: 10),
                                        ),
                                      )
                                    : const Icon(Icons.chevron_right),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => StaffThreadPage(
                                        threadId: id,
                                        title: '${t['title'] ?? t['peer_name'] ?? 'Staff chat'}',
                                      ),
                                    ),
                                  ).then((_) => load());
                                },
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}

class StaffThreadPage extends StatefulWidget { final int threadId; final String title; const StaffThreadPage({super.key,required this.threadId,required this.title}); @override State<StaffThreadPage> createState()=>_StaffThreadPageState(); }
class _StaffThreadPageState extends State<StaffThreadPage> {
  final input=TextEditingController(); final scroll=ScrollController(); List<dynamic> messages=[]; bool loading=true,sending=false; String? error; int myUserId=0; Timer? refreshTimer;
  @override void initState(){super.initState();loadMe().then((_)=>load());refreshTimer=Timer.periodic(const Duration(seconds:6),(_)=>load());}
  Future<void> loadMe() async {try{final m=await TaskoraeApi.instance.getMap('/me');myUserId=int.tryParse('${m['user']?['id']}')??0;}catch(_){}}
  @override void dispose(){refreshTimer?.cancel();input.dispose();scroll.dispose();super.dispose();}
  Future<void> load() async {try{final v=await TaskoraeApi.instance.getStaffMessages(widget.threadId);if(mounted)setState(()=>messages=v);}catch(e){if(mounted)setState(()=>error=e.toString());}if(mounted){setState(()=>loading=false);WidgetsBinding.instance.addPostFrameCallback((_){if(scroll.hasClients)scroll.jumpTo(scroll.position.maxScrollExtent);});}}
  Future<void> send() async {final body=input.text.trim();if(body.isEmpty||sending)return;setState(()=>sending=true);try{await TaskoraeApi.instance.sendStaffMessage(widget.threadId,body);input.clear();await load();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}if(mounted)setState(()=>sending=false);}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.title)),body:Column(children:[Expanded(child:loading?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Text(error!)):RefreshIndicator(onRefresh:load,child:ListView.builder(controller:scroll,padding:const EdgeInsets.all(12),itemCount:messages.length,itemBuilder:(ctx,i){final m=Map<String,dynamic>.from(messages[i]);final mine=(int.tryParse('${m['sender_user_id']}')??-1)==myUserId;return Align(alignment:mine?Alignment.centerRight:Alignment.centerLeft,child:Container(constraints:const BoxConstraints(maxWidth:300),margin:const EdgeInsets.symmetric(vertical:4),padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:mine?const Color(0xFFFFE8E8):Colors.white,borderRadius:BorderRadius.circular(13)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[if(!mine)Text('${m['sender_name']??''}',style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:brand)),Text('${m['body']??''}')])));}))),SafeArea(top:false,child:Padding(padding:const EdgeInsets.fromLTRB(10,6,10,10),child:Row(children:[Expanded(child:TextField(controller:input,minLines:1,maxLines:4,decoration:const InputDecoration(hintText:'Message your colleague...',border:OutlineInputBorder(),contentPadding:EdgeInsets.symmetric(horizontal:12,vertical:10)))),const SizedBox(width:8),IconButton.filled(onPressed:sending?null:send,style:IconButton.styleFrom(backgroundColor:brand),icon:sending?const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)):const Icon(Icons.send,color:Colors.white))])))]));
}

class DashboardPage extends StatefulWidget{const DashboardPage({super.key});@override State<DashboardPage> createState()=>_DashboardPageState();}
class _DashboardPageState extends State<DashboardPage>{Map<String,dynamic>? data;String? error;@override void initState(){super.initState();load();}Future<void> load()async{try{final d=await TaskoraeApi.instance.getMap('/dashboard');if(mounted)setState(()=>data=d);}catch(e){if(mounted)setState(()=>error=e.toString());}}@override Widget build(BuildContext c){final d=data??{};return RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(18),children:[const Text('Business overview',style:TextStyle(fontSize:23,fontWeight:FontWeight.w800)),const SizedBox(height:4),const Text('Your workspace at a glance',style:TextStyle(color:Colors.black54)),const SizedBox(height:18),if(error!=null)Text(error!,style:const TextStyle(color:Colors.red)),if(data==null)const LinearProgressIndicator(),GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,mainAxisSpacing:12,crossAxisSpacing:12,childAspectRatio:1.45,children:[_stat('Customers',d['customers'],'people_alt'),_stat('Leads',d['leads'],'trending_up'),_stat('Open jobs',d['open_jobs'],'build_circle'),_stat('Open quotes',d['open_quotes'],'request_quote'),_stat('Unpaid invoices',d['unpaid_invoices'],'payments'),_stat('Low stock',d['low_stock'],'inventory_2')]),const SizedBox(height:22),const Text('Quick access',style:TextStyle(fontWeight:FontWeight.w800,fontSize:18)),const SizedBox(height:10),Wrap(spacing:9,runSpacing:9,children:['Customers','Jobs & repairs','Communications','Quotations','Inventory','Reports'].map((s)=>ActionChip(label:Text(s),onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>ModuleListPage(title:s,path:_path(s)))))).toList())]));}Widget _stat(String label,dynamic value,String icon){return Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFE9EAED))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Icon(_icon(icon),color:brand),Text('${value??'—'}',style:const TextStyle(fontSize:26,fontWeight:FontWeight.w800)),Text(label,style:const TextStyle(color:Colors.black54,fontSize:12))]));}}
IconData _icon(String s)=>switch(s){'people_alt'=>Icons.people_alt_outlined,'trending_up'=>Icons.trending_up,'build_circle'=>Icons.build_circle_outlined,'request_quote'=>Icons.request_quote_outlined,'payments'=>Icons.payments_outlined,_=>Icons.inventory_2_outlined};
String _path(String s)=>switch(s){'Customers'=>'/customers','Jobs & repairs'=>'/jobs','Quotations'=>'/documents?type=quotation','Inventory'=>'/products','Communications'=>'/conversations','Reports'=>'/dashboard',_=>'/dashboard'};

class CustomersPage extends StatefulWidget{const CustomersPage({super.key});@override State<CustomersPage> createState()=>_CustomersPageState();}
class _CustomersPageState extends State<CustomersPage> {
  List<dynamic> items = [];
  bool busy = true;
  final search = TextEditingController();

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() => busy = true);
    try {
      items = await TaskoraeApi.instance.getItems('/customers', {'search': search.text});
    } catch (_) {}
    if (mounted) setState(() => busy = false);
  }

  Future<void> add() async {
    final n = TextEditingController();
    final e = TextEditingController();
    final p = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('New customer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: n, decoration: const InputDecoration(labelText: 'Customer / company name')),
            TextField(controller: e, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: p, decoration: const InputDecoration(labelText: 'Phone')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (ok == true && n.text.trim().isNotEmpty) {
      await TaskoraeApi.instance.postMap('/customers', {
        'display_name': n.text,
        'email': e.text,
        'phone': p.text,
      });
      await load();
    }

    n.dispose();
    e.dispose();
    p.dispose();
  }

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: search,
              onSubmitted: (_) => load(),
              decoration: InputDecoration(
                hintText: 'Search customers',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(onPressed: load, icon: const Icon(Icons.search)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          Expanded(
            child: busy
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: load,
                    child: ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (c, i) {
                        final x = Map<String, dynamic>.from(items[i]);
                        return Card(
                          color: Colors.white,
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: brand.withOpacity(.1),
                              child: const Icon(Icons.person, color: brand),
                            ),
                            title: Text('${x['display_name'] ?? ''}'),
                            subtitle: Text('${x['email'] ?? ''}  ${x['phone'] ?? ''}'),
                            trailing: const Icon(Icons.chevron_right),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: brand,
        onPressed: add,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class JobsPage extends StatelessWidget{const JobsPage({super.key});@override Widget build(BuildContext c)=>const ModuleListPage(title:'Jobs & repairs',path:'/jobs');}
class FinancePage extends StatelessWidget{const FinancePage({super.key});@override Widget build(BuildContext c)=>const ModuleListPage(title:'Finance documents',path:'/documents');}
class MorePage extends StatelessWidget{const MorePage({super.key});@override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(16),children:[for(final s in ['Communications','Inventory','Email marketing','Reports','Notifications','My profile'])Card(color:Colors.white,child:ListTile(title:Text(s),leading:const Icon(Icons.grid_view),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>ModuleListPage(title:s,path:_path(s)))))),const SizedBox(height:20),OutlinedButton.icon(onPressed:()async{await TaskoraeApi.instance.logout();if(c.mounted)Navigator.pushAndRemoveUntil(c,MaterialPageRoute(builder:(_)=>const LoginPage()),(_)=>false);},icon:const Icon(Icons.logout),label:const Text('Sign out'))]);}
class ModuleListPage extends StatefulWidget{final String title,path;const ModuleListPage({super.key,required this.title,required this.path});@override State<ModuleListPage> createState()=>_ModuleListPageState();}
class _ModuleListPageState extends State<ModuleListPage>{List<dynamic> items=[];bool busy=true;String? error;@override void initState(){super.initState();load();}Future<void> load()async{try{final path=widget.path.split('?').first;final q=widget.path.contains('?')?{'type':widget.path.split('type=').last}:null;items=await TaskoraeApi.instance.getItems(path,q);}catch(e){error=e.toString();}if(mounted)setState(()=>busy=false);}@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(widget.title)),body:busy?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Padding(padding:const EdgeInsets.all(20),child:Text(error!))):RefreshIndicator(onRefresh:load,child:items.isEmpty?ListView(children:[const SizedBox(height:160),const Icon(Icons.inbox_outlined,size:50,color:Colors.black38),const Center(child:Text('No records found'))]):ListView.separated(padding:const EdgeInsets.all(12),itemCount:items.length,separatorBuilder:(_,__)=>const SizedBox(height:7),itemBuilder:(c,i){final x=Map<String,dynamic>.from(items[i]);final title=x['reference']??x['document_number']??x['name']??x['sku']??x['id']??'Record';final sub=[x['customer_name'],x['display_name'],x['status'],x['document_type'],x['total'],x['stock_qty']].where((v)=>v!=null&&'$v'.isNotEmpty).join(' • ');return Card(color:Colors.white,child:ListTile(title:Text('$title',style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text(sub),trailing:const Icon(Icons.chevron_right),onTap:()=>showDialog(context:c,builder:(d)=>AlertDialog(title:Text('$title'),content:SingleChildScrollView(child:Text(x.entries.map((e)=>'${e.key}: ${e.value}').join('\n'))),actions:[TextButton(onPressed:()=>Navigator.pop(d),child:const Text('Close'))]))));})));}
