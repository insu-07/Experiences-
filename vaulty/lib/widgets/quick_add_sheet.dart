import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/vaulty_provider.dart';
import '../utils/formatters.dart';

class QuickAddSheet extends StatefulWidget {
  const QuickAddSheet({super.key});
  @override
  State<QuickAddSheet> createState()=>_QuickAddSheetState();
}
class _QuickAddSheetState extends State<QuickAddSheet> {
  final _form=GlobalKey<FormState>(); final _amount=TextEditingController(); final _note=TextEditingController();
  String _type='expense',_category='Food',_account='Cash'; DateTime _date=DateTime.now();
  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    final p=context.read<VaultyProvider>();
    final categories=_type=='income'?['Salary','Freelance','Business','Other']:['Travel','Food','Bills','Shopping','Health','Entertainment','Other'];
    if ((_type == 'income' || _type == 'expense') && !categories.contains(_category)) {\n      _category = categories.first;\n    }
    return SafeArea(child: Padding(padding: EdgeInsets.fromLTRB(20,12,20,MediaQuery.of(context).viewInsets.bottom+18),child: Form(key:_form,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      Center(child:Container(width:42,height:4,decoration:BoxDecoration(color:Theme.of(context).dividerColor,borderRadius:BorderRadius.circular(4)))),
      const SizedBox(height:18),const Text('Quick add',style:TextStyle(fontSize:22,fontWeight:FontWeight.w800)),
      const SizedBox(height:14),
      Wrap(spacing:7,children:[for(final t in ['expense','income','goal','debt']) ChoiceChip(label:Text({'expense':'Expense','income':'Income','goal':'Goal deposit','debt':'Debt / Loan'}[t]!),selected:_type==t,onSelected:(_)=>setState(() {_type=t;_category=t=='goal'&&p.goals.isNotEmpty?p.goals.first.id:t=='debt'?'Payable':t=='income'?'Salary':'Food';}))]),
      const SizedBox(height:12),
      TextFormField(controller:_amount,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Amount (₹)',prefixText:'₹ '),validator:(v)=>double.tryParse(v??'')==null||double.parse(v!)<=0?'Enter a valid amount':null),
      const SizedBox(height:10),
      if(_type=='goal' && p.goals.isEmpty) const Text('Create a savings goal first in the Goals tab.')
      else if(_type=='goal' && p.goals.isNotEmpty) DropdownButtonFormField<String>(value:_category,decoration:const InputDecoration(labelText:'Savings goal'),items:p.goals.map((g)=>DropdownMenuItem(value:g.id,child:Text(g.name))).toList(),onChanged:(v)=>setState(()=>_category=v??p.goals.first.id))
      else if(_type!='debt') DropdownButtonFormField<String>(value:_category,decoration:const InputDecoration(labelText:'Category'),items:categories.map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(),onChanged:(v)=>setState(()=>_category=v??categories.first)),
      if(_type=='debt') DropdownButtonFormField<String>(value:_category,decoration:const InputDecoration(labelText:'Debt type'),items:['Payable','Receivable'].map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(),onChanged:(v)=>setState(()=>_category=v??'Payable')),
      const SizedBox(height:10),
      DropdownButtonFormField<String>(value:_account,decoration:const InputDecoration(labelText:'Account / Wallet'),items:['Cash','Bank','UPI / Wallet'].map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(),onChanged:(v)=>_account=v??'Cash'),
      const SizedBox(height:10),
      TextFormField(controller:_note,decoration:const InputDecoration(labelText:'Note (optional)')),
      const SizedBox(height:10),
      OutlinedButton.icon(onPressed:()async{final d=await showDatePicker(context:context,initialDate:_date,firstDate:DateTime(2000),lastDate:DateTime(2100));if(d!=null)setState(()=>_date=d);},icon:const Icon(Icons.calendar_today_outlined),label:Text(shortDate(_date))),
      const SizedBox(height:12),
      SizedBox(width:double.infinity,child:FilledButton(onPressed:(){
        if(!_form.currentState!.validate())return;final amount=double.parse(_amount.text);
        if(_type=='goal'){if(p.goals.isEmpty)return;p.deposit(_category,amount);}
        else if(_type=='debt'){p.addDebt({'name':_note.text.trim().isEmpty?'Debt / Loan':_note.text.trim(),'amount':amount,'kind':_category.toLowerCase(),'due':_date.toIso8601String(),'status':'open'});}
        else{p.addTransaction(type:_type,amount:amount,category:_category,date:_date,note:_note.text.trim(),account:_account);}
        Navigator.pop(context);
      },child:const Text('Save entry'))),
    ]))));
  }
}
