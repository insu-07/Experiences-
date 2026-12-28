import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/finance_models.dart';

class VaultyProvider extends ChangeNotifier {
  static const _key = 'vaulty_local_v1';
  final _uuid = const Uuid();
  List<FinanceTransaction> transactions = [];
  List<SavingsGoal> goals = [];
  Map<String, double> goalAllocationPercentages = {};
  List<Map<String,dynamic>> debts = [], accounts = [], investments = [], bills = [], categories = [];
  double budget = 0;
  bool darkMode = false;
  bool ready = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String,dynamic>;
        transactions = ((j['transactions'] as List?)??[]).map((e)=>FinanceTransaction.fromJson(Map<String,dynamic>.from(e))).toList();
        goals = ((j['goals'] as List?)??[]).map((e)=>SavingsGoal.fromJson(Map<String,dynamic>.from(e))).toList();
        goalAllocationPercentages = (j['goalAllocationPercentages'] as Map? ?? {}).map((k,v) => MapEntry(k.toString(), (v as num).toDouble()));
        debts = _maps(j['debts']); accounts = _maps(j['accounts']); investments = _maps(j['investments']); bills = _maps(j['bills']); categories = _maps(j['categories']);
        budget = (j['budget'] as num? ?? 0).toDouble(); darkMode = j['darkMode'] == true;
      } catch (_) { /* Keep a clean empty state if an old/corrupt backup is found. */ }
    }
    ready = true; notifyListeners();
  }
  List<Map<String,dynamic>> _maps(dynamic v) => ((v as List?)??[]).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
  Map<String,dynamic> toJson()=>{'version':1,'transactions':transactions.map((e)=>e.toJson()).toList(),'goals':goals.map((e)=>e.toJson()).toList(),'goalAllocationPercentages':goalAllocationPercentages,'debts':debts,'accounts':accounts,'investments':investments,'bills':bills,'categories':categories,'budget':budget,'darkMode':darkMode};
  Future<void> save() async { final p=await SharedPreferences.getInstance(); await p.setString(_key,jsonEncode(toJson())); notifyListeners(); }
  double get income => transactions.where((e)=>e.type=='income').fold(0,(s,e)=>s+e.amount);
  double get expenses => transactions.where((e)=>e.type=='expense').fold(0,(s,e)=>s+e.amount);
  double get savings => goals.fold(0,(s,e)=>s+e.saved);
  double get debtTotal => debts.where((e)=>e['status']!='paid' && e['kind']=='payable').fold(0,(s,e)=>s+(e['amount'] as num).toDouble());
  double get investmentTotal => investments.fold(0,(s,e)=>s+((e['value'] as num?)?.toDouble()??0));
  double get netWorth => savings + investmentTotal - debtTotal;
  void addTransaction({required String type,required double amount,required String category,required DateTime date,String note='',String account='Cash'}) {
    transactions.insert(0,FinanceTransaction(id:_uuid.v4(),type:type,amount:amount,category:category,date:date,note:note,account:account));
    if (type == 'income') {
      for (final goal in goals) {
        final percent = goalAllocationPercentages[goal.id] ?? 0;
        if (percent > 0) {
          final allocation = amount * percent / 100;
          final index = goals.indexWhere((item) => item.id == goal.id);
          if (index >= 0) {
            final current = goals[index];
            goals[index] = SavingsGoal(id: current.id, name: current.name, target: current.target, saved: current.saved + allocation, deadline: current.deadline, tasks: current.tasks);
          }
        }
      }
    }
    save();
  }
  void updateTransaction(FinanceTransaction t) { final i=transactions.indexWhere((e)=>e.id==t.id); if(i>=0){transactions[i]=t;save();} }
  FinanceTransaction? removeTransaction(String id) { final i=transactions.indexWhere((e)=>e.id==id); if(i<0)return null; final x=transactions.removeAt(i);save();return x; }
  void restoreTransaction(FinanceTransaction t) { transactions.insert(0,t);save(); }
  void addGoal(String name,double target,DateTime deadline) { goals.add(SavingsGoal(id:_uuid.v4(),name:name,target:target,saved:0,deadline:deadline,tasks:[]));save(); }
  void deposit(String id,double amount) { final i=goals.indexWhere((e)=>e.id==id);if(i<0)return;final g=goals[i];goals[i]=SavingsGoal(id:g.id,name:g.name,target:g.target,saved:g.saved+amount,deadline:g.deadline,tasks:g.tasks);save(); }
  void addDebt(Map<String,dynamic> item){debts.add({...item,'id':_uuid.v4()});save();}
  bool setGoalAllocation(String id, double percent) {
    if (!goals.any((goal) => goal.id == id) || percent < 0 || percent > 100) return false;
    final otherTotal = goalAllocationPercentages.entries.where((entry) => entry.key != id).fold<double>(0, (sum, entry) => sum + entry.value);
    if (otherTotal + percent > 100.0001) return false;
    if (percent == 0) { goalAllocationPercentages.remove(id); } else { goalAllocationPercentages[id] = percent; }
    save();
    return true;
  }
  void deleteGoal(String id) {
    goals.removeWhere((goal) => goal.id == id);
    goalAllocationPercentages.remove(id);
    save();
  }
  void markDebtPaid(String id){final i=debts.indexWhere((e)=>e['id']==id);if(i>=0){debts[i]['status']='paid';save();}}
  void toggleTheme(){darkMode=!darkMode;save();}
  Future<void> importJson(String raw) async { final j=jsonDecode(raw) as Map<String,dynamic>; transactions=((j['transactions'] as List?)??[]).map((e)=>FinanceTransaction.fromJson(Map<String,dynamic>.from(e))).toList(); goals=((j['goals'] as List?)??[]).map((e)=>SavingsGoal.fromJson(Map<String,dynamic>.from(e))).toList(); goalAllocationPercentages=(j['goalAllocationPercentages'] as Map? ?? {}).map((k,v)=>MapEntry(k.toString(),(v as num).toDouble())); debts=_maps(j['debts']);accounts=_maps(j['accounts']);investments=_maps(j['investments']);bills=_maps(j['bills']);categories=_maps(j['categories']);budget=(j['budget'] as num? ?? 0).toDouble();await save(); }
  Future<void> clearAll() async {transactions=[];goals=[];goalAllocationPercentages={};debts=[];accounts=[];investments=[];bills=[];categories=[];budget=0;await save();}
}
