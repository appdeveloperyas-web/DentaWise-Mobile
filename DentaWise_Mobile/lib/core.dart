import 'dart:math' as math;

double nonnegative(num value) => value.isFinite ? math.max(0, value).toDouble() : 0;
double cents(num value) => (value * 100).round() / 100;

class Estimate {
  final double quote, eligible, deductible, potential, paid, outOfPocket, remaining;
  final bool limited;
  const Estimate({required this.quote, required this.eligible, required this.deductible,
    required this.potential, required this.paid, required this.outOfPocket,
    required this.remaining, required this.limited});

  factory Estimate.calculate({required double quote, required double eligible,
    required double rate, required double deductible, required double balance}) {
    quote = cents(nonnegative(quote));
    eligible = math.min(quote, cents(nonnegative(eligible)));
    rate = math.min(100, nonnegative(rate)) / 100;
    deductible = math.min(eligible, cents(nonnegative(deductible)));
    balance = cents(nonnegative(balance));
    final potential = cents(math.max(0, eligible - deductible) * rate);
    final paid = cents(math.min(quote, math.min(potential, nonnegative(balance))));
    return Estimate(quote: cents(quote), eligible: cents(eligible),
      deductible: cents(deductible), potential: potential, paid: paid,
      outOfPocket: cents(quote - paid), remaining: cents(math.max(0, balance - paid)),
      limited: potential > nonnegative(balance));
  }
}

double number(Object? v) => v is num ? nonnegative(v) : 0;
String string(Object? v) => v is String ? v : '';
String money(num value) {
  final parts = nonnegative(value).toStringAsFixed(2).split('.');
  final whole = parts.first.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '\$$whole.${parts.last}';
}
String dateKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
DateTime? parseDateKey(String value) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return null;
  final date = DateTime.tryParse(value);
  return date != null && dateKey(date) == value ? date : null;
}
int? daysUntil(String value, {DateTime? now}) {
  final date = parseDateKey(value);
  if (date == null) return null;
  final today = now ?? DateTime.now();
  return DateTime.utc(date.year,date.month,date.day).difference(DateTime.utc(today.year,today.month,today.day)).inDays;
}
const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String prettyDate(String value) {
  final d = parseDateKey(value);
  return d == null ? 'Not set' : '${months[d.month - 1]} ${d.day}, ${d.year}';
}

class Plan {
  final String id, member, provider, renewal, periodStart;
  final double maximum, startingUsed, rate;
  const Plan({required this.id, required this.member, required this.provider, required this.renewal,
    required this.maximum, required this.startingUsed, required this.rate, this.periodStart = ''});
  factory Plan.fromJson(Map<String,dynamic> j) => Plan(id:string(j['id']), member:string(j['member']),
    provider:string(j['provider']),renewal:string(j['renewal']),maximum:number(j['maximum']),
    startingUsed:number(j['startingUsed']),rate:number(j['rate']),periodStart:string(j['periodStart']));
  Map<String,dynamic> toJson()=>{'id':id,'member':member,'provider':provider,'renewal':renewal,
    'maximum':maximum,'startingUsed':startingUsed,'rate':rate,'periodStart':periodStart};
  // Renewal is the first day of the next benefit period. Older saved plans
  // without a start date retain their recorded history until renewal.
  bool includesDate(String value) {
    final date = parseDateKey(value), end = parseDateKey(renewal);
    final start = periodStart.isEmpty ? null : parseDateKey(periodStart);
    if (date == null || end == null || (periodStart.isNotEmpty && start == null)) return false;
    return date.isBefore(end) && (start == null || !date.isBefore(start));
  }
  bool currentOn(DateTime now) => includesDate(dateKey(now));
  double used(List<Expense> expenses) => cents(startingUsed + expenses.where((e)=>e.planId==id && includesDate(e.date)).fold<double>(0,(a,e)=>a+e.paid));
  double left(List<Expense> expenses) => cents(math.max(0,maximum-used(expenses)));
}

class Expense {
  final String id, planId, service, date;
  final double invoice, paid;
  const Expense({required this.id, required this.planId, required this.service, required this.date, required this.invoice, required this.paid});
  factory Expense.fromJson(Map<String,dynamic> j)=>Expense(id:string(j['id']),planId:string(j['planId']),
    service:string(j['service']),date:string(j['date']),invoice:number(j['invoice']),paid:number(j['paid']));
  Map<String,dynamic> toJson()=>{'id':id,'planId':planId,'service':service,'date':date,'invoice':invoice,'paid':paid};
  double get outOfPocket=>cents(math.max(0,invoice-paid));
}
class Appointment {
  final String id, member, label, date;
  final bool done;
  const Appointment({required this.id,required this.member,required this.label,required this.date,required this.done});
  factory Appointment.fromJson(Map<String,dynamic> j)=>Appointment(id:string(j['id']),member:string(j['member']),label:string(j['label']),date:string(j['date']),done:j['done']==true);
  Map<String,dynamic> toJson()=>{'id':id,'member':member,'label':label,'date':date,'done':done};
  Appointment toggle()=>Appointment(id:id,member:member,label:label,date:date,done:!done);
}
class Quote {
  final String id, clinic, service, notes;
  final double price;
  const Quote({required this.id,required this.clinic,required this.service,required this.notes,required this.price});
  factory Quote.fromJson(Map<String,dynamic> j)=>Quote(id:string(j['id']),clinic:string(j['clinic']),service:string(j['service']),notes:string(j['notes']),price:number(j['price']));
  Map<String,dynamic> toJson()=>{'id':id,'clinic':clinic,'service':service,'notes':notes,'price':price};
}
class Workspace {
  final List<Plan> plans;
  final List<Expense> expenses;
  final List<Appointment> appointments;
  final List<Quote> quotes;
  Workspace({required this.plans,required this.expenses,required this.appointments,required this.quotes});
  factory Workspace.empty()=>Workspace(plans:[],expenses:[],appointments:[],quotes:[]);
  factory Workspace.demo({DateTime? now}) {
    final today=now??DateTime.now();
    String at(int offset)=>dateKey(today.add(Duration(days:offset)));
    return Workspace(plans:[
      Plan(id:'p1',member:'Alex Morgan',provider:'Sample employer plan',maximum:2000,startingUsed:260,rate:80,renewal:at(36),periodStart:at(-90)),
      Plan(id:'p2',member:'Jordan Morgan',provider:'Sample partner plan',maximum:1500,startingUsed:350,rate:70,renewal:at(90),periodStart:at(-90)),
    ],expenses:[
      Expense(id:'e1',planId:'p1',service:'Dental cleaning',date:at(-28),invoice:180,paid:144),
      Expense(id:'e2',planId:'p1',service:'Dental filling',date:at(-12),invoice:420,paid:336),
      Expense(id:'e3',planId:'p2',service:'Dental exam',date:at(-5),invoice:150,paid:105),
    ],appointments:[
      Appointment(id:'a1',member:'Alex Morgan',label:'Routine dental visit',date:at(14),done:false)
    ],quotes:[
      Quote(id:'q1',clinic:'Sample Clinic A',service:'Dental cleaning',price:180,notes:'Ask whether examination is included.'),
      Quote(id:'q2',clinic:'Sample Clinic B',service:'Dental cleaning',price:210,notes:'Ask for an itemized written estimate.')
    ]);
  }
  factory Workspace.fromJson(Map<String,dynamic> j) => Workspace(
    plans:(j['plans'] as List).map((e)=>Plan.fromJson(Map<String,dynamic>.from(e as Map))).toList(),
    expenses:(j['expenses'] as List).map((e)=>Expense.fromJson(Map<String,dynamic>.from(e as Map))).toList(),
    appointments:(j['appointments'] as List).map((e)=>Appointment.fromJson(Map<String,dynamic>.from(e as Map))).toList(),
    quotes:(j['quotes'] as List).map((e)=>Quote.fromJson(Map<String,dynamic>.from(e as Map))).toList());
  Map<String,dynamic> toJson()=>{'plans':plans.map((e)=>e.toJson()).toList(),'expenses':expenses.map((e)=>e.toJson()).toList(),
    'appointments':appointments.map((e)=>e.toJson()).toList(),'quotes':quotes.map((e)=>e.toJson()).toList()};
  double get max=>plans.fold<double>(0,(a,p)=>a+p.maximum);
  double get used=>plans.fold<double>(0,(a,p)=>a+p.used(expenses));
  double get left=>plans.fold<double>(0,(a,p)=>a+p.left(expenses));
  Plan? plan(String id){for(final p in plans){if(p.id==id)return p;}return null;}
}
