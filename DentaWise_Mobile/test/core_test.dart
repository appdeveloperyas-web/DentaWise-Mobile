import 'package:flutter_test/flutter_test.dart';
import 'package:dentawise/core.dart';

void main(){
  test('seeded household has correct balances', () {
    final w=Workspace.demo(now:DateTime(2026,12,28));
    expect(w.max,3500);
    expect(w.used,1195);
    expect(w.left,2305);
    expect(w.plan('p1')!.left(w.expenses),1260);
  });
  test('reimbursement updates plan balance',(){
    final w=Workspace.demo();
    w.expenses.add(Expense(id:'test',planId:'p1',service:'Sample',date:dateKey(DateTime.now()),invoice:100,paid:80));
    expect(w.left,2225);
    w.expenses.removeWhere((x)=>x.id=='test');
    expect(w.left,2305);
  });
  test('quote and deductible calculated accurately',(){
    final e=Estimate.calculate(quote:1000,eligible:800,rate:80,deductible:50,balance:1260);
    expect(e.paid,600);
    expect(e.outOfPocket,400);
    expect(e.remaining,660);
  });
  test('annual maximum caps payment',(){
    final e=Estimate.calculate(quote:1000,eligible:800,rate:80,deductible:50,balance:300);
    expect(e.paid,300);
    expect(e.outOfPocket,700);
    expect(e.limited,true);
  });
  test('no insurance pays nothing',(){
    final e=Estimate.calculate(quote:100,eligible:100,rate:0,deductible:0,balance:0);
    expect(e.paid,0);
    expect(e.outOfPocket,100);
  });
  test('eligible fee cannot exceed quote and rate is capped',(){
    final e=Estimate.calculate(quote:100,eligible:200,rate:120,deductible:0,balance:100);
    expect(e.paid,100);
  });
  test('deductible cannot exceed eligible fee',(){
    expect(Estimate.calculate(quote:100,eligible:100,rate:100,deductible:120,balance:100).paid,0);
  });
  test('date difference uses calendar days',(){
    expect(daysUntil('2027-01-01',now:DateTime(2026,12,28,8)),4);
  });
  test('workspace round trip preserves all entries',(){
    final w=Workspace.demo();final restored=Workspace.fromJson(w.toJson());
    expect(restored.toJson(),w.toJson());
  });
  test('plan balance never negative',(){
    const p=Plan(id:'x',member:'Test',provider:'Demo',renewal:'2027-01-01',maximum:100,startingUsed:200,rate:80);
    expect(p.left([]),0);
  });
  test('invalid calendar dates are rejected', () {
    expect(daysUntil('2027-02-30'), isNull);
    expect(prettyDate('invalid'), 'Not set');
    expect(parseDateKey('2028-02-29'), DateTime(2028,2,29));
  });
  test('estimate rejects non-finite negative inputs', () {
    final e = Estimate.calculate(quote: double.nan, eligible: 200, rate: double.infinity, deductible: -5, balance: -10);
    expect(e.quote, 0);
    expect(e.paid, 0);
    expect(e.outOfPocket, 0);
    expect(e.remaining, 0);
  });
  test('currency rounding never promises more than the recorded balance', () {
    final e = Estimate.calculate(quote: 10.011, eligible: 10.011, rate: 100, deductible: 0, balance: 5.004);
    expect(e.paid, 5);
    expect(e.outOfPocket, 5.01);
    expect(e.remaining, 0);
    expect(e.limited, isTrue);
  });
  test('benefit period includes its start but excludes renewal and prior expenses', () {
    const p=Plan(id:'p',member:'Sample',provider:'Demo',renewal:'2028-01-01',periodStart:'2027-01-01',maximum:1000,startingUsed:20,rate:79.5);
    expect(p.includesDate('2027-01-01'),isTrue);
    expect(p.includesDate('2028-01-01'),isFalse);
    expect(p.includesDate('2026-12-31'),isFalse);
    expect(p.includesDate('2027-02-30'),isFalse);
    expect(p.currentOn(DateTime(2028,1,1)),isFalse);
    const expenses=[
      Expense(id:'a',planId:'p',service:'Sample',date:'2026-12-31',invoice:100,paid:80),
      Expense(id:'b',planId:'p',service:'Sample',date:'2027-01-01',invoice:100,paid:80),
      Expense(id:'c',planId:'p',service:'Sample',date:'2028-01-01',invoice:100,paid:80)
    ];
    expect(p.used(expenses),100);
    expect(p.left(expenses),900);
    expect(Plan.fromJson(p.toJson()).periodStart,'2027-01-01');
  });
  test('legacy storage without period start preserves earlier history', () {
    final j=Workspace.demo(now:DateTime(2027,1,1)).plans.first.toJson()..remove('periodStart');
    final p=Plan.fromJson(j);
    expect(p.periodStart,'');
    expect(p.includesDate('2026-12-31'),isTrue);
  });
  test('fractional coverage rates preserve cents', () {
    expect(Estimate.calculate(quote:100,eligible:100,rate:79.5,deductible:0,balance:100).paid,79.5);
  });
  test('appointment completion round trips through saved data', () {
    final w = Workspace.demo();
    w.appointments[0] = w.appointments[0].toggle();
    expect(Workspace.fromJson(w.toJson()).appointments[0].done, isTrue);
  });
}
