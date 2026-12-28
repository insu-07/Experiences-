import 'dart:convert';
import 'dart:io';
import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/finance_models.dart';
import '../providers/vaulty_provider.dart';
import '../utils/formatters.dart';
import '../widgets/quick_add_sheet.dart';

class MainShell extends StatefulWidget {
 const MainShell({super.key});
 @override State<MainShell> createState()=>_MainShellState();
}
class _MainShellState extends State<MainShell>{
 int tab=0; String filter='All',search='',category='All';
 final searchCtrl=TextEditingController();
 @override void dispose(){searchCtrl.dispose();super.dispose();}
 void add()=>showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Theme.of(context).scaffoldBackgroundColor,builder:(_)=>const QuickAddSheet());
 @override
 Widget build(BuildContext context) {
  final p = context.watch<VaultyProvider>();
  return Scaffold(
   appBar: AppBar(
    title: const Text('Vaulty', style: TextStyle(fontWeight: FontWeight.w800)),
    actions: [
     IconButton(
      tooltip: 'Add transaction',
      onPressed: add,
      icon: const Icon(Icons.add_rounded),
     ),
     const SizedBox(width: 4),
    ],
   ),
   body: IndexedStack(
    index: tab,
    children: [home(p), moneyTab(p), goalsTab(p), more(p)],
   ),
   floatingActionButton: FloatingActionButton(
    onPressed: add,
    tooltip: 'Quick add',
    child: const Icon(Icons.add_rounded),
   ),
   bottomNavigationBar: NavigationBar(
    selectedIndex: tab,
    onDestinationSelected: (value) => setState(() => tab = value),
    destinations: const [
     NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
     NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Money'),
     NavigationDestination(icon: Icon(Icons.flag_outlined), selectedIcon: Icon(Icons.flag), label: 'Goals'),
     NavigationDestination(icon: Icon(Icons.more_horiz), selectedIcon: Icon(Icons.more), label: 'More'),
    ],
   ),
  );
 }
 Widget home(VaultyProvider p) {
  final now = DateTime.now();
  final monthItems = p.transactions.where((t) =>
   t.date.year == now.year && t.date.month == now.month).toList();
  final monthIncome = monthItems.where((t) => t.type == 'income')
   .fold<double>(0, (sum, t) => sum + t.amount);
  final monthSpent = monthItems.where((t) => t.type == 'expense')
   .fold<double>(0, (sum, t) => sum + t.amount);

  return ListView(
   padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
   children: [
    Text(
     'Your money, made simple.',
     style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13),
    ),
    const SizedBox(height: 14),
    Container(
     width: double.infinity,
     padding: const EdgeInsets.all(22),
     decoration: BoxDecoration(
      gradient: const LinearGradient(
       begin: Alignment.topLeft,
       end: Alignment.bottomRight,
       colors: [Color(0xFF123B45), Color(0xFF087E70)],
      ),
      borderRadius: BorderRadius.circular(24),
     ),
     child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
       const Text('Net balance', style: TextStyle(color: Colors.white70)),
       const SizedBox(height: 8),
       Text(
        money(p.income - p.expenses),
        style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
       ),
       const SizedBox(height: 4),
       const Text('Total income minus expenses', style: TextStyle(color: Colors.white70, fontSize: 12)),
      ],
     ),
    ),
    const SizedBox(height: 12),
    Row(
     children: [
      Expanded(child: card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
       const Icon(Icons.south_west_rounded, color: Colors.green),
       const SizedBox(height: 8),
       const Text('Income', style: TextStyle(fontSize: 12)),
       const SizedBox(height: 3),
       FittedBox(child: Text(money(monthIncome), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
       const Text('This month', style: TextStyle(fontSize: 10, color: Colors.grey)),
      ]))),
      const SizedBox(width: 10),
      Expanded(child: card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
       const Icon(Icons.north_east_rounded, color: Colors.redAccent),
       const SizedBox(height: 8),
       const Text('Spent', style: TextStyle(fontSize: 12)),
       const SizedBox(height: 3),
       FittedBox(child: Text(money(monthSpent), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
       const Text('This month', style: TextStyle(fontSize: 10, color: Colors.grey)),
      ]))),
     ],
    ),
    heading('Monthly budget', 'Edit', () => budget(p)),
    card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
     Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const Text('Spent so far'),
      Text(money(monthSpent), style: const TextStyle(fontWeight: FontWeight.w700)),
     ]),
     const SizedBox(height: 10),
     ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
       minHeight: 8,
       value: p.budget <= 0 ? 0 : (monthSpent / p.budget).clamp(0.0, 1.0).toDouble(),
      ),
     ),
     const SizedBox(height: 8),
     Text(
      p.budget <= 0
       ? 'Set a monthly budget to keep track.'
       : monthSpent > p.budget
        ? 'Over budget by ${money(monthSpent - p.budget)}'
        : '${money(p.budget - monthSpent)} left this month',
      style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
     ),
    ])),
    heading('Recent activity', 'See all', () => setState(() => tab = 1)),
    if (p.transactions.isEmpty)
     empty('Nothing here yet', 'Add your first income or expense.', Icons.receipt_long_outlined)
    else
     ...p.transactions.take(4).map((t) => transactionTile(t, p)),
    if (p.goals.isNotEmpty) ...[
     heading('Savings goals', 'View all', () => setState(() => tab = 2)),
     ...p.goals.take(2).map((g) => goalTile(g, p)),
    ],
   ],
  );
 }
 Widget moneyTab(VaultyProvider p) {
  final items = p.transactions.where((t) {
   final typeMatches = filter == 'All' ||
    (filter == 'Income' && t.type == 'income') ||
    (filter == 'Expenses' && t.type == 'expense');
   final text = '${t.category} ${t.note} ${t.account}'.toLowerCase();
   return typeMatches && text.contains(search.toLowerCase());
  }).toList();

  return ListView(
   padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
   children: [
    const Text('Transactions', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
    const SizedBox(height: 4),
    Text('All your income and spending in one place.', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
    const SizedBox(height: 14),
    TextField(
     controller: searchCtrl,
     decoration: const InputDecoration(
      prefixIcon: Icon(Icons.search),
      hintText: 'Search transactions',
     ),
     onChanged: (value) => setState(() => search = value),
    ),
    const SizedBox(height: 10),
    Wrap(
     spacing: 8,
     children: ['All', 'Income', 'Expenses', 'Debts & Loans'].map((value) =>
      ChoiceChip(
       label: Text(value),
       selected: filter == value,
       onSelected: (_) => setState(() => filter = value),
      ),
     ).toList(),
    ),
    const SizedBox(height: 8),
    if (filter == 'Debts & Loans') ...[
     Align(
      alignment: Alignment.centerLeft,
      child: FilledButton.tonalIcon(
       onPressed: () => addDebt(p),
       icon: const Icon(Icons.add),
       label: const Text('Add debt or loan'),
      ),
     ),
     if (p.debts.isEmpty)
      empty('No debts or loans', 'Your records will appear here.', Icons.handshake_outlined),
     ...p.debts.map((d) => debtTile(d, p)),
    ] else if (items.isEmpty)
     empty('No transactions found', 'Try another search or add a new entry.', Icons.receipt_long_outlined)
    else
     ...items.map((t) => transactionTile(t, p)),
   ],
  );
 }
 Widget goalsTab(VaultyProvider p)=>ListView(padding:const EdgeInsets.all(16),children:[Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('Savings goals',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900)),FilledButton(onPressed:()=>addGoal(p),child:const Text('New goal'))]),if(p.goals.isEmpty)empty('No goals created','Set a target and deadline.',Icons.flag_outlined)else...p.goals.map((g)=>goalTile(g,p))]);
 Widget stats(VaultyProvider p) {
  final sums = <String, double>{};
  for (final t in p.transactions.where((t) => t.type == 'expense')) {
    sums[t.category] = (sums[t.category] ?? 0) + t.amount;
  }
  final entries = sums.entries.toList();
  final palette = [Colors.teal, Colors.blue, Colors.orange, Colors.purple, Colors.pink, Colors.cyan];
  final now = DateTime.now();
  final months = List.generate(6, (i) {
    final d = DateTime(now.year, now.month - 5 + i);
    final xs = p.transactions.where((t) => t.date.year == d.year && t.date.month == d.month);
    final inc = xs.where((t) => t.type == 'income').fold<double>(0, (a, t) => a + t.amount);
    final exp = xs.where((t) => t.type == 'expense').fold<double>(0, (a, t) => a + t.amount);
    return [inc, exp];
  });
  final maxY = months.expand((e) => e).fold<double>(100, (a, b) => a > b ? a : b) * 1.2;
  return ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('Insights', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      Row(children: [
        Expanded(child: metric('Income', money(p.income))),
        Expanded(child: metric('Expenses', money(p.expenses))),
      ]),
      heading('Expense breakdown', '', null),
      card(entries.isEmpty
          ? empty('No expense data', 'Add expenses to see breakdown.', Icons.pie_chart)
          : SizedBox(
              height: 210,
              child: PieChart(PieChartData(
                centerSpaceRadius: 44,
                sections: [
                  for (var i = 0; i < entries.length; i++)
                    PieChartSectionData(
                      value: entries[i].value,
                      color: palette[i % palette.length],
                      title: entries[i].key,
                      radius: 40,
                      titleStyle: const TextStyle(fontSize: 9, color: Colors.white),
                    ),
                ],
              )),
            )),
      heading('Income vs expenses', '6 months', null),
      card(SizedBox(
        height: 210,
        child: BarChart(BarChartData(
          maxY: maxY,
          barGroups: [
            for (var i = 0; i < 6; i++)
              BarChartGroupData(x: i, barRods: [
                BarChartRodData(toY: months[i][0], color: Colors.teal, width: 8),
                BarChartRodData(toY: months[i][1], color: Colors.pink, width: 8),
              ]),
          ],
          titlesData: const FlTitlesData(
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
        )),
      )),
      metric('Net worth', money(p.netWorth)),
    ],
  );
 }
 Widget more(VaultyProvider p) => ListView(
  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
  children: [
   const Text('More', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
   const SizedBox(height: 4),
   Text('Tools and settings', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
   const SizedBox(height: 14),
   card(Column(children: [
    ListTile(
     leading: const Icon(Icons.insights_outlined),
     title: const Text('Insights'),
     subtitle: const Text('See income and expense charts'),
     trailing: const Icon(Icons.chevron_right),
     onTap: () => Navigator.push(context, MaterialPageRoute(
      builder: (_) => Scaffold(
       appBar: AppBar(title: const Text('Insights')),
       body: stats(p),
      ),
     )),
    ),
    const Divider(height: 1),
    SwitchListTile(
     secondary: const Icon(Icons.dark_mode_outlined),
     title: const Text('Dark appearance'),
     value: p.darkMode,
     onChanged: (_) => p.toggleTheme(),
    ),
   ])),
   const SizedBox(height: 10),
   ExpansionTile(
    leading: const Icon(Icons.account_balance_wallet_outlined),
    title: const Text('Accounts & wallets'),
    subtitle: Text('${p.accounts.length} saved'),
    children: [
     ...p.accounts.map(simpleTile),
     ListTile(leading: const Icon(Icons.add), title: const Text('Add account'), onTap: () => addSimple(p, 'Account')),
    ],
   ),
   ExpansionTile(
    leading: const Icon(Icons.trending_up_outlined),
    title: const Text('Investments'),
    subtitle: Text('${p.investments.length} saved'),
    children: [
     ...p.investments.map(simpleTile),
     ListTile(leading: const Icon(Icons.add), title: const Text('Add investment'), onTap: () => addSimple(p, 'Investment')),
    ],
   ),
   ExpansionTile(
    leading: const Icon(Icons.event_note_outlined),
    title: const Text('Bills & subscriptions'),
    subtitle: Text('${p.bills.length} saved'),
    children: [
     ...p.bills.map(simpleTile),
     ListTile(leading: const Icon(Icons.add), title: const Text('Add bill'), onTap: () => addSimple(p, 'Bill')),
    ],
   ),
   heading('Backup & restore', '', null),
   card(Column(children: [
    ListTile(leading: const Icon(Icons.ios_share), title: const Text('Export backup'), onTap: () => exportBackup(p)),
    ListTile(leading: const Icon(Icons.file_open_outlined), title: const Text('Import backup'), onTap: () => importBackup(p)),
   ])),
   const SizedBox(height: 12),
   ListTile(
    leading: const Icon(Icons.delete_outline, color: Colors.red),
    title: const Text('Clear all data', style: TextStyle(color: Colors.red)),
    subtitle: const Text('Remove all records from this device'),
    onTap: () => clearData(p),
   ),
  ],
 );
 Widget metric(String label,String value)=>card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:TextStyle(color:Theme.of(context).hintColor,fontSize:10)),FittedBox(child:Text(value,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13)))]));
 Widget card(Widget child)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:child));
 Widget heading(String title,String action,VoidCallback? cb)=>Padding(padding:const EdgeInsets.only(top:14,bottom:6),child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:16)),if(action.isNotEmpty)TextButton(onPressed:cb,child:Text(action))]));
 Widget empty(String title,String sub,IconData icon)=>Padding(padding:const EdgeInsets.all(20),child:Column(children:[Icon(icon,size:32,color:Theme.of(context).hintColor),Text(title,style:const TextStyle(fontWeight:FontWeight.w800)),Text(sub,textAlign:TextAlign.center,style:TextStyle(color:Theme.of(context).hintColor,fontSize:12))]));
 Widget transactionTile(FinanceTransaction t,VaultyProvider p){final inc=t.type=='income';return Card(child:ListTile(leading:Icon(inc?Icons.south_west:Icons.north_east,color:inc?Colors.green:Colors.red),title:Text(t.note.isEmpty?t.category:t.note),subtitle:Text(t.category+' · '+shortDate(t.date)),trailing:Row(mainAxisSize:MainAxisSize.min,children:[Text((inc?'+':'−')+money(t.amount),style:TextStyle(color:inc?Colors.green:Colors.red,fontWeight:FontWeight.w800)),PopupMenuButton<String>(onSelected:(v){if(v=='delete'){final old=p.removeTransaction(t.id);if(old!=null)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:const Text('Deleted'),duration:const Duration(seconds:5),action:SnackBarAction(label:'UNDO',onPressed:()=>p.restoreTransaction(old))));}else editTransaction(t,p);},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))])])));}
 Widget goalTile(SavingsGoal g,VaultyProvider p) {
  final days = g.deadline.difference(DateTime.now()).inDays.clamp(1, 99999);
  final remaining = (g.target - g.saved).clamp(0, double.infinity);
  final daily = remaining / days;
  final progress = g.target <= 0 ? 0.0 : (g.saved / g.target).clamp(0.0, 1.0).toDouble();
  final autoPercent = p.goalAllocationPercentages[g.id] ?? 0;
  return card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Expanded(child: Text(g.name, style: const TextStyle(fontWeight: FontWeight.w900))),
      PopupMenuButton<String>(
        tooltip: 'Goal options',
        onSelected: (value) { if (value == 'delete') deleteGoal(g, p); },
        itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, color: Colors.red), SizedBox(width: 8), Text('Delete goal')]))],
      ),
    ]),
    LinearProgressIndicator(value: progress),
    Text(money(g.saved) + ' / ' + money(g.target)),
    Text('Save ' + money(daily) + ' daily · ' + money(daily * 30) + ' monthly'),
    if (autoPercent > 0)
      Text('Automatic income saving: ${autoPercent.toStringAsFixed(autoPercent % 1 == 0 ? 0 : 1)}%', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.w600, fontSize: 12))
    else
      Text('Automatic income saving is off', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
    Wrap(spacing: 6, children: [
      FilledButton.tonal(onPressed: () => deposit(g, p), child: const Text('Add funds')),
      OutlinedButton(onPressed: () => setGoalAllocation(g, p), child: const Text('Auto-save %')),
      TextButton(onPressed: () => tasks(g, p), child: const Text('Checklist')),
    ]),
  ]));
 }
 Future<void> setGoalAllocation(SavingsGoal g, VaultyProvider p) async {
  final current = p.goalAllocationPercentages[g.id] ?? 0;
  final controller = TextEditingController(text: current.toString());
  final ok = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
    title: Text('Auto-save to ${g.name}'),
    content: TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(labelText: 'Percentage of each income', suffixText: '%', helperText: 'Enter 0 to turn this off. Total across all goals cannot exceed 100%.'),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save')),
    ],
  )) ?? false;
  if (ok) {
    final percent = double.tryParse(controller.text.trim());
    if (percent == null || percent < 0 || percent > 100 || !p.setGoalAllocation(g.id, percent)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid percentage. Combined goal allocations must be 100% or less.')));
    }
  }
  controller.dispose();
 }
 Future<void> deleteGoal(SavingsGoal g, VaultyProvider p) async {
  final ok = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
    title: const Text('Delete this goal?'),
    content: Text('Delete "${g.name}" and its saved goal record? This cannot be undone.'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete')),
    ],
  )) ?? false;
  if (ok) p.deleteGoal(g.id);
 }
 Widget debtTile(Map<String,dynamic> d,VaultyProvider p)=>Card(child:ListTile(title:Text(d['name'].toString()),subtitle:Text(d['kind'].toString()+' · Due '+shortDate(parseDate(d['due']))+' · '+d['status'].toString()),trailing:d['status']=='paid'?const Icon(Icons.check_circle,color:Colors.green):TextButton(onPressed:()=>p.markDebtPaid(d['id'].toString()),child:Text(money((d['amount'] as num).toDouble())+' · Paid'))));
 Widget simpleTile(Map<String,dynamic> a)=>Card(child:ListTile(title:Text(a['name'].toString()),subtitle:Text(a['type'].toString()),trailing:Text(money(((a['value']??a['balance']??0) as num).toDouble()))));
 Future<bool> amountDialog(String title,TextEditingController c)async=>await showDialog<bool>(context:context,builder:(x)=>AlertDialog(title:Text(title),content:TextField(controller:c,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Amount (₹)')),actions:[TextButton(onPressed:()=>Navigator.pop(x,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(x,true),child:const Text('Save'))]))??false;
 Future<void> budget(VaultyProvider p)async{final c=TextEditingController(text:p.budget.toStringAsFixed(0));if(await amountDialog('Monthly budget',c)){p.budget=double.tryParse(c.text)??p.budget;p.save();}}
 Future<void> addGoal(VaultyProvider p)async{final n=TextEditingController(),a=TextEditingController();DateTime d=DateTime.now().add(const Duration(days:180));await showDialog(context:context,builder:(x)=>StatefulBuilder(builder:(x,set)=>AlertDialog(title:const Text('New savings goal'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:const InputDecoration(labelText:'Goal name')),TextField(controller:a,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Target amount')),TextButton(onPressed:()async{final z=await showDatePicker(context:x,initialDate:d,firstDate:DateTime.now(),lastDate:DateTime(2100));if(z!=null)set(()=>d=z);},child:Text(shortDate(d)))]),actions:[TextButton(onPressed:()=>Navigator.pop(x),child:const Text('Cancel')),FilledButton(onPressed:(){final v=double.tryParse(a.text);if(n.text.isNotEmpty&&v!=null&&v>0){p.addGoal(n.text,v,d);Navigator.pop(x);}},child:const Text('Create'))])));}
 Future<void> deposit(SavingsGoal g,VaultyProvider p)async{final c=TextEditingController();if(await amountDialog('Add funds to '+g.name,c)){final v=double.tryParse(c.text);if(v!=null&&v>0)p.deposit(g.id,v);}}
 Future<void> tasks(SavingsGoal g,VaultyProvider p)async{final c=TextEditingController();await showDialog(context:context,builder:(x)=>AlertDialog(title:Text(g.name+' checklist'),content:Column(mainAxisSize:MainAxisSize.min,children:[...g.tasks.map((t)=>CheckboxListTile(value:t['done']==true,title:Text(t['text'].toString()),onChanged:(v){setState(()=>t['done']=v==true);p.save();})),TextField(controller:c,decoration:const InputDecoration(labelText:'Add action'))]),actions:[TextButton(onPressed:()=>Navigator.pop(x),child:const Text('Close')),FilledButton(onPressed:(){if(c.text.isNotEmpty){g.tasks.add({'text':c.text,'done':false});p.save();}Navigator.pop(x);},child:const Text('Add'))]));}
 Future<void> addDebt(VaultyProvider p)async{final n=TextEditingController(),a=TextEditingController();String k='payable';await showDialog(context:context,builder:(x)=>StatefulBuilder(builder:(x,set)=>AlertDialog(title:const Text('Add debt / loan'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:const InputDecoration(labelText:'Name')),TextField(controller:a,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Amount')),DropdownButtonFormField<String>(value:k,items:const [DropdownMenuItem(value:'payable',child:Text('Payable')),DropdownMenuItem(value:'receivable',child:Text('Receivable'))],onChanged:(v)=>set(()=>k=v??'payable'))]),actions:[TextButton(onPressed:()=>Navigator.pop(x),child:const Text('Cancel')),FilledButton(onPressed:(){final v=double.tryParse(a.text);if(n.text.isNotEmpty&&v!=null&&v>0){p.addDebt({'name':n.text,'amount':v,'kind':k,'due':DateTime.now().add(const Duration(days:30)).toIso8601String(),'status':'open'});Navigator.pop(x);}},child:const Text('Save'))])));}
 Future<void> addCategory(VaultyProvider p)async{final c=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(x)=>AlertDialog(title:const Text('Add category'),content:TextField(controller:c),actions:[TextButton(onPressed:()=>Navigator.pop(x,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(x,true),child:const Text('Add'))]));if(ok==true&&c.text.trim().isNotEmpty){p.categories.add({'name':c.text.trim(),'icon':'🏷️'});p.save();}}
 Future<void> editTransaction(FinanceTransaction t,VaultyProvider p)async{final c=TextEditingController(text:t.amount.toString());if(await amountDialog('Edit amount',c)){final v=double.tryParse(c.text);if(v!=null&&v>0)p.updateTransaction(FinanceTransaction(id:t.id,type:t.type,amount:v,category:t.category,date:t.date,note:t.note,account:t.account));}}
 Future<void> addSimple(VaultyProvider p,String type)async{final n=TextEditingController(),a=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(x)=>AlertDialog(title:Text('Add '+type),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:InputDecoration(labelText:type+' name')),TextField(controller:a,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Value / amount (₹)'))]),actions:[TextButton(onPressed:()=>Navigator.pop(x,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(x,true),child:const Text('Save'))]));final v=double.tryParse(a.text)??0;if(ok==true&&n.text.trim().isNotEmpty){final m={'name':n.text.trim(),'value':v,'balance':v,'type':type};if(type=='Account')p.accounts.add(m);if(type=='Investment')p.investments.add(m);if(type=='Bill')p.bills.add(m);p.save();}}
 Future<void> exportBackup(VaultyProvider p)async{final d=await getApplicationDocumentsDirectory();final f=File(d.path+'/vaulty-backup.json');await f.writeAsString(const JsonEncoder.withIndent('  ').convert(p.toJson()));await Share.shareXFiles([XFile(f.path)],text:'Vaulty backup');}
 Future<void> importBackup(VaultyProvider p)async{try{final r=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['json']);if(r==null||r.files.single.path==null)return;final ok=await showDialog<bool>(context:context,builder:(x)=>AlertDialog(title:const Text('Restore backup?'),content:const Text('This replaces current data.'),actions:[TextButton(onPressed:()=>Navigator.pop(x,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(x,true),child:const Text('Restore'))]))??false;if(ok)await p.importJson(await File(r.files.single.path!).readAsString());}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Import failed: '+e.toString())));}}
 Future<void> clearData(VaultyProvider p)async{final ok=await showDialog<bool>(context:context,builder:(x)=>AlertDialog(title:const Text('Clear all data?'),content:const Text('This permanently removes all Vaulty records from this device.'),actions:[TextButton(onPressed:()=>Navigator.pop(x,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(x,true),child:const Text('Clear all'))]))??false;if(ok)await p.clearAll();}
}
