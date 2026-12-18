import 'package:flutter/material.dart';

const _bg = Color(0xFFFAF6EE);
const _card = Colors.white;
const _ink = Color(0xFF2A1C12);
const _muted = Color(0xFF6B5848);
const _primary = Color(0xFF4A2F1E);
const _accent = Color(0xFFE8742A);
const _line = Color(0xFFE9DFD0);
const _hero = Color(0xFF3B2418);
const _green = Color(0xFF2F6B4F);
const _peach = Color(0xFFFBE3CF);

class FinfoldAdminApp extends StatelessWidget {
  const FinfoldAdminApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finfold Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true, scaffoldBackgroundColor: _bg,
        colorScheme: ColorScheme.fromSeed(seedColor: _primary, surface: _bg),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(backgroundColor: _bg, foregroundColor: _ink, elevation: 0),
        inputDecorationTheme: InputDecorationTheme(
          filled: true, fillColor: Colors.white,
          hintStyle: const TextStyle(color: _muted),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _line)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _line)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _accent, width: 1.5)),
        ),
      ),
      home: const AdminShell(),
    );
  }
}

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  bool loggedIn = false;
  int page = 0;
  final email = TextEditingController(text: 'admin@finfold.app');
  final password = TextEditingController();
  final search = TextEditingController();
  int nextId = 20;

  final List<Map<String,dynamic>> users = [
    {'id':1,'name':'Areeba Khan','email':'areeba.k@example.com','joined':'Mar 12, 2026','last':'Nov 27, 2026','status':'Active','plan':'Plus','tx':214,'device':'Android 14'},
    {'id':2,'name':'Hamza Raza','email':'hamza.r@example.com','joined':'Apr 02, 2026','last':'Nov 26, 2026','status':'Active','plan':'Free','tx':98,'device':'Android 13'},
    {'id':3,'name':'Mahnoor Iqbal','email':'mahnoor.i@example.com','joined':'May 19, 2026','last':'Nov 20, 2026','status':'Active','plan':'Free','tx':41,'device':'iPhone 14'},
    {'id':4,'name':'Bilal Ahmed','email':'bilal.a@example.com','joined':'Jun 07, 2026','last':'Oct 02, 2026','status':'Suspended','plan':'Free','tx':12,'device':'Android 12'},
    {'id':5,'name':'Sana Tariq','email':'sana.t@example.com','joined':'Jun 21, 2026','last':'Nov 28, 2026','status':'Active','plan':'Plus','tx':305,'device':'iPhone 15'},
    {'id':6,'name':'Usman Farooq','email':'usman.f@example.com','joined':'Jul 14, 2026','last':'Nov 25, 2026','status':'Active','plan':'Free','tx':77,'device':'Android 14'},
    {'id':7,'name':'Zainab Malik','email':'zainab.m@example.com','joined':'Aug 01, 2026','last':'Nov 10, 2026','status':'Active','plan':'Free','tx':23,'device':'Android 13'},
    {'id':8,'name':'Daniyal Shah','email':'daniyal.s@example.com','joined':'Aug 30, 2026','last':'Sep 15, 2026','status':'Active','plan':'Free','tx':9,'device':'Android 11'},
    {'id':9,'name':'Hira Aslam','email':'hira.a@example.com','joined':'Sep 09, 2026','last':'Nov 27, 2026','status':'Active','plan':'Plus','tx':160,'device':'iPhone 13'},
    {'id':10,'name':'Talha Mehmood','email':'talha.m@example.com','joined':'Oct 03, 2026','last':'Nov 22, 2026','status':'Active','plan':'Free','tx':35,'device':'Android 14'},
    {'id':11,'name':'Iqra Noor','email':'iqra.n@example.com','joined':'Oct 18, 2026','last':'Nov 28, 2026','status':'Active','plan':'Free','tx':28,'device':'Android 13'},
    {'id':12,'name':'Faizan Ali','email':'faizan.a@example.com','joined':'Nov 05, 2026','last':'Nov 24, 2026','status':'Active','plan':'Free','tx':11,'device':'Android 12'},
  ];
  final List<Map<String,dynamic>> categories = [
    {'name':'Food','kind':'Expense','uses':1420,'archived':false},{'name':'Transport','kind':'Expense','uses':980,'archived':false},
    {'name':'Bills','kind':'Expense','uses':760,'archived':false},{'name':'Shopping','kind':'Expense','uses':610,'archived':false},
    {'name':'Health','kind':'Expense','uses':240,'archived':false},{'name':'Education','kind':'Expense','uses':190,'archived':false},
    {'name':'Entertainment','kind':'Expense','uses':330,'archived':false},{'name':'Salary','kind':'Income','uses':420,'archived':false},
    {'name':'Freelance','kind':'Income','uses':150,'archived':false},{'name':'Gifts','kind':'Income','uses':60,'archived':true},
  ];
  final List<Map<String,dynamic>> plans = [
    {'name':'Netflix','price':1500,'cycle':'Monthly'},{'name':'Spotify','price':480,'cycle':'Monthly'},
    {'name':'YouTube Premium','price':390,'cycle':'Monthly'},{'name':'iCloud+ 200GB','price':330,'cycle':'Monthly'},
    {'name':'Canva Pro','price':3900,'cycle':'Yearly'},{'name':'Gym membership','price':6000,'cycle':'Monthly'},
  ];
  final List<Map<String,dynamic>> reports = [
    {'from':'Hamza Raza','type':'Bug','status':'Open','text':'When I add an expense after midnight it lands on the previous day.','reply':''},
    {'from':'Mahnoor Iqbal','type':'Feature','status':'Open','text':'Please add a yearly view for subscriptions so I can see the total I pay per year.','reply':''},
    {'from':'Usman Farooq','type':'Account','status':'In progress','text':'I changed phones and cannot sign in. The reset email does not arrive.','reply':'We are checking your account now.'},
    {'from':'Sana Tariq','type':'Bug','status':'Resolved','text':'The month chips are cut off on my small screen.','reply':'Fixed in the latest update. Thank you.'},
  ];
  final List<Map<String,dynamic>> announcements = [
    {'title':'Subscriptions got smarter','body':'Renewal dates now show in the activity feed.','aud':'All users','date':'Nov 12, 2026'},
    {'title':'Plus plan discount','body':'Yearly Plus is 20% off until the end of the month.','aud':'Free users','date':'Nov 03, 2026'},
  ];

  static const labels = ['Overview','Users','Categories','Subscription catalog','Reports & support','Announcements'];
  static const icons = [Icons.dashboard_outlined,Icons.people_alt_outlined,Icons.category_outlined,Icons.subscriptions_outlined,Icons.support_agent_outlined,Icons.campaign_outlined];

  @override void dispose(){email.dispose();password.dispose();search.dispose();super.dispose();}
  void toast(String s){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s),behavior:SnackBarBehavior.floating));}
  void showUser(Map<String,dynamic> u) {
    showDialog(context:context,builder:(ctx)=>AlertDialog(
      title:Text(u['name']), content:SizedBox(width:420,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(u['email']),const SizedBox(height:16),_detail('Account status',u['status']),_detail('Plan',u['plan']),_detail('Joined',u['joined']),_detail('Last active',u['last']),_detail('Transactions', '${u['tx']}'),_detail('Device',u['device']),
        const SizedBox(height:12),const Text('User data preview',style:TextStyle(fontWeight:FontWeight.bold)),const Text('Transactions, budgets and subscriptions are shown here as demo account data.'),
      ])),actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Close')),
        FilledButton.tonal(onPressed:(){setState(()=>u['status']=u['status']=='Active'?'Suspended':'Active');Navigator.pop(ctx);toast('User status updated');},child:Text(u['status']=='Active'?'Suspend account':'Reactivate')),
      ]));
  }
  void addCategory() {
    final name=TextEditingController(); String kind='Expense';
    showDialog(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,upd)=>AlertDialog(title:const Text('Add default category'),content:Column(mainAxisSize:MainAxisSize.min,children:[
      TextField(controller:name,decoration:const InputDecoration(labelText:'Category name',hintText:'e.g. Travel')),
      const SizedBox(height:12),DropdownButtonFormField<String>(value:kind,items:['Expense','Income'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>upd(()=>kind=v!),decoration:const InputDecoration(labelText:'Type')),
    ]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:(){if(name.text.trim().isNotEmpty){setState(()=>categories.add({'name':name.text.trim(),'kind':kind,'uses':0,'archived':false}));Navigator.pop(ctx);}},child:const Text('Add category'))])));
  }
  void addPlan() {
    final name=TextEditingController(),price=TextEditingController(); String cycle='Monthly';
    showDialog(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,upd)=>AlertDialog(title:const Text('Add subscription catalog item'),content:Column(mainAxisSize:MainAxisSize.min,children:[
      TextField(controller:name,decoration:const InputDecoration(labelText:'Service name')),
      const SizedBox(height:10),TextField(controller:price,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Suggested price (PKR)')),
      const SizedBox(height:10),DropdownButtonFormField<String>(value:cycle,items:['Monthly','Yearly'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>upd(()=>cycle=v!),decoration:const InputDecoration(labelText:'Billing cycle')),
    ]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:(){final p=int.tryParse(price.text);if(name.text.trim().isNotEmpty&&p!=null){setState(()=>plans.add({'name':name.text.trim(),'price':p,'cycle':cycle}));Navigator.pop(ctx);}},child:const Text('Add item'))])));
  }
  void addAnnouncement() {
    final title=TextEditingController(),body=TextEditingController(); String aud='All users';
    showDialog(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,upd)=>AlertDialog(title:const Text('New announcement'),content:SizedBox(width:420,child:Column(mainAxisSize:MainAxisSize.min,children:[
      TextField(controller:title,decoration:const InputDecoration(labelText:'Title')),
      const SizedBox(height:10),TextField(controller:body,maxLines:3,decoration:const InputDecoration(labelText:'Message')),
      const SizedBox(height:10),DropdownButtonFormField<String>(value:aud,items:['All users','Free users','Plus users'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>upd(()=>aud=v!),decoration:const InputDecoration(labelText:'Audience')),
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:(){if(title.text.trim().isNotEmpty&&body.text.trim().isNotEmpty){setState(()=>announcements.insert(0,{'title':title.text.trim(),'body':body.text.trim(),'aud':aud,'date':'Today'}));Navigator.pop(ctx);toast('Announcement published (demo)');}},child:const Text('Publish'))])));
  }
  void openReport(Map<String,dynamic> r) {
    final reply=TextEditingController(text:r['reply']);
    showDialog(context:context,builder:(ctx)=>AlertDialog(title:Text('Report from ${r['from']}'),content:SizedBox(width:440,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('${r['type']} · ${r['status']}',style:const TextStyle(color:_muted)),const SizedBox(height:12),Text(r['text']),const SizedBox(height:16),TextField(controller:reply,maxLines:3,decoration:const InputDecoration(labelText:'Admin reply')),
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Close')),TextButton(onPressed:(){setState(()=>r['status']='Resolved');Navigator.pop(ctx);},child:const Text('Mark resolved')),FilledButton(onPressed:(){setState((){r['reply']=reply.text;r['status']='In progress';});Navigator.pop(ctx);toast('Reply saved (demo)');},child:const Text('Save reply'))]));
  }

  @override Widget build(BuildContext context) {
    if(!loggedIn) return _login();
    final width=MediaQuery.sizeOf(context).width;
    final mobile=width<760;
    return Scaffold(
      drawer: mobile ? Drawer(child:_sidebar()) : null,
      body: Row(children:[
        if(!mobile) SizedBox(width:244,child:_sidebar()),
        Expanded(child:Column(children:[
          _topbar(mobile),
          Expanded(child:Padding(padding:EdgeInsets.fromLTRB(mobile?16:28,20,mobile?16:28,24),child:_page())),
        ])),
      ]),
    );
  }
  Widget _login()=>Scaffold(body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(22),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:420),child:Container(padding:const EdgeInsets.all(30),decoration:BoxDecoration(color:_card,borderRadius:BorderRadius.circular(24),border:Border.all(color:_line)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
    const Icon(Icons.account_balance_wallet_rounded,color:_accent,size:38),const SizedBox(height:18),const Text('Finfold',style:TextStyle(fontSize:32,fontWeight:FontWeight.w900,color:_ink)),const Text('ADMIN CONSOLE',style:TextStyle(letterSpacing:2,color:_muted,fontSize:11,fontWeight:FontWeight.bold)),const SizedBox(height:28),
    const Text('Welcome back',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold)),const SizedBox(height:6),const Text('Sign in to manage the Finfold platform.',style:TextStyle(color:_muted)),const SizedBox(height:22),
    TextField(controller:email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Admin email',prefixIcon:Icon(Icons.mail_outline))),
    const SizedBox(height:14),TextField(controller:password,obscureText:true,decoration:const InputDecoration(labelText:'Password',prefixIcon:Icon(Icons.lock_outline))),
    const SizedBox(height:20),SizedBox(width:double.infinity,height:50,child:FilledButton(style:FilledButton.styleFrom(backgroundColor:_primary),onPressed:(){setState(()=>loggedIn=true);},child:const Text('Sign in'))),
    const SizedBox(height:12),const Text('Demo login · any email and password',style:TextStyle(color:_muted,fontSize:12)),
  ]))))));
  Widget _sidebar()=>Container(color:_hero,padding:const EdgeInsets.fromLTRB(16,26,16,18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Padding(padding:EdgeInsets.fromLTRB(10,0,0,2),child:Text('Finfold',style:TextStyle(color:Color(0xFFF6EEE4),fontSize:27,fontWeight:FontWeight.w900))),
    const Padding(padding:EdgeInsets.only(left:10,bottom:24),child:Text('ADMIN CONSOLE',style:TextStyle(color:Color(0xFFE6D3C0),fontSize:10,letterSpacing:1.8))),
    for(int i=0;i<labels.length;i++) Padding(padding:const EdgeInsets.only(bottom:5),child:InkWell(borderRadius:BorderRadius.circular(12),onTap:(){setState(()=>page=i);if(MediaQuery.sizeOf(context).width<760)Navigator.pop(context);},child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:13),decoration:BoxDecoration(color:page==i?_peach:Colors.transparent,borderRadius:BorderRadius.circular(12)),child:Row(children:[
      Icon(icons[i],size:19,color:page==i?_primary:const Color(0xFFF1E4D4)),const SizedBox(width:12),Expanded(child:Text(labels[i],style:TextStyle(color:page==i?_primary:const Color(0xFFF1E4D4),fontWeight:page==i?FontWeight.w700:FontWeight.w500))),
      if(i==4&&reports.where((r)=>r['status']!='Resolved').isNotEmpty)Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:2),decoration:BoxDecoration(color:_accent,borderRadius:BorderRadius.circular(20)),child:Text('${reports.where((r)=>r['status']!='Resolved').length}',style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold))),
    ])))),
    const Spacer(),Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.white.withOpacity(.08),borderRadius:BorderRadius.circular(14)),child:const Row(children:[CircleAvatar(radius:17,backgroundColor:_peach,child:Text('AD',style:TextStyle(color:_primary,fontWeight:FontWeight.bold))),SizedBox(width:10),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Administrator',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w600)),Text('admin@finfold.app',style:TextStyle(color:Color(0xFFE6D3C0),fontSize:11))])]))
  ]));
  Widget _topbar(bool mobile)=>Container(height:72,padding:const EdgeInsets.symmetric(horizontal:20),decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:_line))),child:Row(children:[
    if(mobile) Builder(builder:(ctx)=>IconButton(onPressed:()=>Scaffold.of(ctx).openDrawer(),icon:const Icon(Icons.menu))),
    Expanded(child:Text(labels[page],style:const TextStyle(fontSize:22,fontWeight:FontWeight.w800,color:_ink))),
    const Icon(Icons.circle,color:_green,size:9),const SizedBox(width:7),const Text('System operational',style:TextStyle(color:_muted,fontSize:12)),
    const SizedBox(width:18),IconButton(tooltip:'Log out',onPressed:()=>setState(()=>loggedIn=false),icon:const Icon(Icons.logout_rounded)),
  ]));
  Widget _page()=>switch(page){
    0=>_overview(),1=>_users(),2=>_categories(),3=>_catalog(),4=>_reports(),_=>_announcements()
  };
  Widget _overview(){
    final active=users.where((u)=>u['status']=='Active').length;
    final plus=users.where((u)=>u['plan']=='Plus').length;
    final open=reports.where((r)=>r['status']!='Resolved').length;
    return ListView(children:[
      _heading('Platform overview','A snapshot of what is happening across Finfold.'),
      LayoutBuilder(builder:(ctx,c){final n=c.maxWidth>950?4:c.maxWidth>570?2:1;return GridView.count(crossAxisCount:n,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisSpacing:14,mainAxisSpacing:14,childAspectRatio:n==1?3.4:2.1,children:[
        _metric('Total users','${users.length}','Registered accounts',Icons.people_alt_outlined,_primary),
        _metric('Active this week','$active','Active accounts',Icons.bolt_outlined,_green),
        _metric('Plus subscribers','$plus','Paid plan users',Icons.workspace_premium_outlined,_accent),
        _metric('Open reports','$open','Waiting for a reply',Icons.support_agent_outlined,_primary),
      ]);}),
      const SizedBox(height:18),LayoutBuilder(builder:(ctx,c)=>Flex(direction:c.maxWidth>800?Axis.horizontal:Axis.vertical,crossAxisAlignment:CrossAxisAlignment.start,children:[
        ExpandedIf(c.maxWidth>800,child:_panel('New signups','Monthly account registrations',_signupChart())),
        if(c.maxWidth>800)const SizedBox(width:16,height:16)else const SizedBox(height:16),
        ExpandedIf(c.maxWidth>800,child:_panel('Most used categories','Expense categories across accounts',Column(children:categories.where((c)=>c['kind']=='Expense'&&c['archived']==false).take(5).map((c)=>_barRow(c['name'],c['uses'],1420)).toList()))),
      ])),
      const SizedBox(height:18),_panel('Recent users','Latest accounts added to Finfold',Column(children:users.take(5).map((u)=>_userRow(u,compact:true)).toList())),
    ]);
  }
  Widget _signupChart()=>SizedBox(height:190,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:List.generate(6,(i){final vals=[3,5,7,9,12,14];return Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:6),child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[
    Text('${vals[i]}',style:const TextStyle(color:_muted,fontSize:11)),const SizedBox(height:6),Container(height:vals[i]*9.2,decoration:BoxDecoration(color:i==5?_accent:_peach,borderRadius:BorderRadius.circular(8))),const SizedBox(height:8),Text(['Jun','Jul','Aug','Sep','Oct','Nov'][i],style:const TextStyle(color:_muted,fontSize:11))
  ])));})));
  Widget _users(){
    final q=search.text.toLowerCase();
    final list=users.where((u)=>'${u['name']} ${u['email']}'.toLowerCase().contains(q)).toList();
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      _heading('User management','Search accounts, review activity and manage access.'),
      Row(children:[Expanded(child:TextField(controller:search,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search by name or email'))),const SizedBox(width:10),Text('${list.length} users',style:const TextStyle(color:_muted))]),
      const SizedBox(height:14),Expanded(child:ListView(children:list.map((u)=>_userRow(u)).toList())),
    ]);
  }
  Widget _userRow(Map<String,dynamic> u,{bool compact=false}){
    return InkWell(onTap:()=>showUser(u),child:Container(padding:const EdgeInsets.symmetric(vertical:13,horizontal:12),decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:_line))),child:Row(children:[
      CircleAvatar(backgroundColor:_peach,child:Text(u['name'].toString().split(' ').map((s)=>s[0]).take(2).join(),style:const TextStyle(color:_primary,fontWeight:FontWeight.bold))),
      const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(u['name'],style:const TextStyle(fontWeight:FontWeight.w700)),Text(u['email'],style:const TextStyle(color:_muted,fontSize:12))])),
      if(!compact&&MediaQuery.sizeOf(context).width>700)Text(u['plan'],style:const TextStyle(color:_muted)),const SizedBox(width:10),
      _pill(u['status']),const SizedBox(width:8),const Icon(Icons.chevron_right,color:_muted),
    ])));
  }
  Widget _categories(){
    final active=categories.where((c)=>c['archived']==false).toList();
    return ListView(children:[
      _heading('Default categories','Manage the categories available when users set up their account.',action:FilledButton.icon(onPressed:addCategory,icon:const Icon(Icons.add),label:const Text('Add category'))),
      _panel('Categories', '${active.length} active · ${categories.length-active.length} archived',Column(children:categories.map((c)=>Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Row(children:[
        Container(width:38,height:38,decoration:BoxDecoration(color:_peach,borderRadius:BorderRadius.circular(11)),child:Icon(c['kind']=='Income'?Icons.south_west:Icons.north_east,color:_primary,size:18)),
        const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(c['name'],style:const TextStyle(fontWeight:FontWeight.w700)),Text('${c['kind']} · ${c['uses']} uses',style:const TextStyle(color:_muted,fontSize:12))])),
        _pill(c['archived']?'Archived':'Active'),
        IconButton(tooltip:c['archived']?'Restore':'Archive',onPressed:()=>setState(()=>c['archived']=!c['archived']),icon:Icon(c['archived']?Icons.unarchive_outlined:Icons.archive_outlined,color:_muted)),
      ]))).toList())),
      const SizedBox(height:14),const Text('New users get these default categories when they set up the app.',style:TextStyle(color:_muted,fontSize:12)),
    ]);
  }
  Widget _catalog(){
    return ListView(children:[
      _heading('Subscription catalog','Suggested subscription services and prices for users.',action:FilledButton.icon(onPressed:addPlan,icon:const Icon(Icons.add),label:const Text('Add service'))),
      _panel('Catalog items','Prices are suggestions and users can change them.',Column(children:plans.map((p)=>Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Row(children:[
        Container(width:42,height:42,decoration:BoxDecoration(color:_peach,borderRadius:BorderRadius.circular(12)),child:const Icon(Icons.subscriptions_outlined,color:_primary)),
        const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(p['name'],style:const TextStyle(fontWeight:FontWeight.w700)),Text(p['cycle'],style:const TextStyle(color:_muted,fontSize:12))])),
        Text('PKR ${p['price']}',style:const TextStyle(fontWeight:FontWeight.w700)),IconButton(onPressed:()=>setState(()=>plans.remove(p)),icon:const Icon(Icons.delete_outline,color:_muted)),
      ]))).toList())),
    ]);
  }
  Widget _reports(){
    return ListView(children:[
      _heading('Reports & support','Review user feedback and keep track of open issues.'),
      Wrap(spacing:10,runSpacing:10,children:[
        _smallMetric('All reports','${reports.length}'),_smallMetric('Open','${reports.where((r)=>r['status']=='Open').length}'),_smallMetric('In progress','${reports.where((r)=>r['status']=='In progress').length}'),_smallMetric('Resolved','${reports.where((r)=>r['status']=='Resolved').length}'),
      ]),const SizedBox(height:14),
      _panel('Support inbox','Select a report to review the message and reply.',Column(children:reports.map((r)=>InkWell(onTap:()=>openReport(r),child:Container(padding:const EdgeInsets.symmetric(vertical:14),decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:_line))),child:Row(children:[
        CircleAvatar(backgroundColor:_peach,child:Text(r['from'].toString()[0],style:const TextStyle(color:_primary,fontWeight:FontWeight.bold))),
        const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(r['from'],style:const TextStyle(fontWeight:FontWeight.w700)),Text(r['text'],maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:_muted,fontSize:12))])),
        const SizedBox(width:8),_pill(r['status']),const Icon(Icons.chevron_right,color:_muted),
      ])))).toList())),
    ]);
  }
  Widget _announcements(){
    return ListView(children:[
      _heading('Announcements','Share product updates and important messages with users.',action:FilledButton.icon(onPressed:addAnnouncement,icon:const Icon(Icons.add),label:const Text('New announcement'))),
      _panel('Published announcements','Messages currently shown in the admin history.',Column(children:announcements.map((a)=>Container(padding:const EdgeInsets.symmetric(vertical:14),decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:_line))),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Container(width:42,height:42,decoration:BoxDecoration(color:_peach,borderRadius:BorderRadius.circular(12)),child:const Icon(Icons.campaign_outlined,color:_primary)),
        const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(a['title'],style:const TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:4),Text(a['body'],style:const TextStyle(color:_muted)),const SizedBox(height:7),Text('${a['aud']} · ${a['date']}',style:const TextStyle(fontSize:11,color:_muted))])),
      ]))).toList())),
    ]);
  }
  Widget _heading(String title,String subtitle,{Widget? action})=>Padding(padding:const EdgeInsets.only(bottom:18),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w900,color:_ink)),const SizedBox(height:5),Text(subtitle,style:const TextStyle(color:_muted))])),
    if(action!=null)action,
  ]));
  Widget _metric(String title,String value,String hint,IconData icon,Color color)=>Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:_card,borderRadius:BorderRadius.circular(18),border:Border.all(color:_line)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Expanded(child:Text(title,style:const TextStyle(color:_muted,fontSize:12))),Icon(icon,color:color)]),const Spacer(),Text(value,style:const TextStyle(fontSize:27,fontWeight:FontWeight.w900,color:_ink)),Text(hint,style:const TextStyle(color:_muted,fontSize:11)),
  ]));
  Widget _smallMetric(String title,String value)=>Container(width:145,padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:_card,borderRadius:BorderRadius.circular(14),border:Border.all(color:_line)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:_muted,fontSize:12)),Text(value,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:20))]));
  Widget _panel(String title,String subtitle,Widget child)=>Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:_card,borderRadius:BorderRadius.circular(18),border:Border.all(color:_line)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800)),const SizedBox(height:4),Text(subtitle,style:const TextStyle(color:_muted,fontSize:12)),const SizedBox(height:16),child,
  ]));
  Widget _barRow(String name,int value,int max)=>Padding(padding:const EdgeInsets.only(bottom:13),child:Column(children:[
    Row(children:[Expanded(child:Text(name,style:const TextStyle(fontWeight:FontWeight.w600))),Text(value.toString(),style:const TextStyle(color:_muted,fontSize:12))]),const SizedBox(height:6),ClipRRect(borderRadius:BorderRadius.circular(20),child:LinearProgressIndicator(value:value/max,minHeight:8,backgroundColor:_bg,color:_accent)),
  ]));
  Widget _pill(String text){final ok=text=='Active'||text=='Resolved';return Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:ok?const Color(0xFFE3F0E7):_peach,borderRadius:BorderRadius.circular(30)),child:Text(text,style:TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:ok?_green:_primary)));}
  Widget _detail(String label,String value)=>Padding(padding:const EdgeInsets.only(bottom:9),child:Row(children:[Expanded(child:Text(label,style:const TextStyle(color:_muted))),Text(value,style:const TextStyle(fontWeight:FontWeight.w600))]));
}
Widget ExpandedIf(bool expand,{required Widget child})=>expand?Expanded(child:child):SizedBox(width:double.infinity,child:child);
