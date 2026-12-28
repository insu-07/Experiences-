class FinanceTransaction {
  FinanceTransaction({required this.id, required this.type, required this.amount, required this.category, required this.date, this.note = '', this.account = 'Cash'});
  final String id, type, category, note, account;
  final double amount;
  final DateTime date;
  Map<String, dynamic> toJson() => {'id':id,'type':type,'amount':amount,'category':category,'date':date.toIso8601String(),'note':note,'account':account};
  factory FinanceTransaction.fromJson(Map<String,dynamic> j) => FinanceTransaction(id:'${j['id']}',type:'${j['type']}',amount:(j['amount'] as num).toDouble(),category:'${j['category']}',date:DateTime.tryParse('${j['date']}') ?? DateTime.now(),note:'${j['note'] ?? ''}',account:'${j['account'] ?? 'Cash'}');
}
class SavingsGoal {
  SavingsGoal({required this.id,required this.name,required this.target,required this.saved,required this.deadline,this.tasks = const []});
  final String id,name; final double target,saved; final DateTime deadline; final List<Map<String,dynamic>> tasks;
  Map<String,dynamic> toJson()=>{'id':id,'name':name,'target':target,'saved':saved,'deadline':deadline.toIso8601String(),'tasks':tasks};
  factory SavingsGoal.fromJson(Map<String,dynamic> j)=>SavingsGoal(id:'${j['id']}',name:'${j['name']}',target:(j['target'] as num).toDouble(),saved:(j['saved'] as num? ?? 0).toDouble(),deadline:DateTime.tryParse('${j['deadline']}')??DateTime.now(),tasks:((j['tasks'] as List?)??[]).map((e)=>Map<String,dynamic>.from(e as Map)).toList());
}
