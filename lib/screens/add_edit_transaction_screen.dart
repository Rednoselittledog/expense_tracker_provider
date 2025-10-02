// lib/screens/add_edit_transaction_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../models/my_transaction.dart';

class AddEditTransactionScreen extends StatefulWidget {
  static const routeName = '/add-edit-transaction';

  const AddEditTransactionScreen({super.key});

  @override
  State<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // ตัวแปรสำหรับเก็บข้อมูลฟอร์ม
  String _title = '';
  double _amount = 0;
  DateTime _selectedDate = DateTime.now();
  TransactionType _type = TransactionType.expense;
  
  bool _isInit = true;
  bool _isLoading = false;
  MyTransaction? _editTransaction;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    if (_isInit) {
      // รับข้อมูลที่ส่งมาจากหน้าก่อนหน้า (ถ้ามี)
      final args = ModalRoute.of(context)?.settings.arguments;
      
      if (args != null && args is MyTransaction) {
        _editTransaction = args;
        _title = _editTransaction!.title;
        _amount = _editTransaction!.amount;
        _selectedDate = _editTransaction!.date;
        _type = _editTransaction!.type;
      }
      
      _isInit = false;
    }
  }

  // ฟังก์ชันเลือกวันที่
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // ฟังก์ชันบันทึกข้อมูล
  Future<void> _saveForm() async {
    // ตรวจสอบความถูกต้องของฟอร์ม
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    _formKey.currentState!.save();
    
    setState(() {
      _isLoading = true;
    });

    try {
      final provider = context.read<TransactionProvider>();
      
      if (_editTransaction == null) {
        // กรณีเพิ่มข้อมูลใหม่
        await provider.addMyTransaction(_title, _amount, _selectedDate, _type);
      } else {
        // กรณีแก้ไขข้อมูล - สร้าง MyTransaction object ตามที่ Provider ต้องการ
        final updatedTransaction = MyTransaction(
          id: _editTransaction!.id,
          title: _title,
          amount: _amount,
          date: _selectedDate,
          type: _type,
        );
        
        await provider.updateTransaction(
          _editTransaction!.id!,
          updatedTransaction,
        );
      }
      
      // กลับไปหน้าก่อนหน้า
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      // แสดง error dialog
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('เกิดข้อผิดพลาด'),
          content: Text('ไม่สามารถบันทึกข้อมูลได้: $error'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('ตกลง'),
            ),
          ],
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editTransaction == null ? 'เพิ่มรายการ' : 'แก้ไขรายการ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveForm,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // ช่องกรอกชื่อรายการ
                    TextFormField(
                      initialValue: _title,
                      decoration: const InputDecoration(
                        labelText: 'ชื่อรายการ',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณากรอกชื่อรายการ';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _title = value!;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // ช่องกรอกจำนวนเงิน
                    TextFormField(
                      initialValue: _amount == 0 ? '' : _amount.toString(),
                      decoration: const InputDecoration(
                        labelText: 'จำนวนเงิน (บาท)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'กรุณากรอกจำนวนเงิน';
                        }
                        if (double.tryParse(value) == null) {
                          return 'กรุณากรอกตัวเลขที่ถูกต้อง';
                        }
                        if (double.parse(value) <= 0) {
                          return 'จำนวนเงินต้องมากกว่า 0';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _amount = double.parse(value!);
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // เลือกประเภท (รายรับ/รายจ่าย)
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text(
                                'ประเภทรายการ',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: RadioListTile<TransactionType>(
                                    title: const Text('รายรับ'),
                                    secondary: const Icon(
                                      Icons.arrow_upward,
                                      color: Colors.green,
                                    ),
                                    value: TransactionType.income,
                                    groupValue: _type,
                                    onChanged: (value) {
                                      setState(() {
                                        _type = value!;
                                      });
                                    },
                                  ),
                                ),
                                Expanded(
                                  child: RadioListTile<TransactionType>(
                                    title: const Text('รายจ่าย'),
                                    secondary: const Icon(
                                      Icons.arrow_downward,
                                      color: Colors.red,
                                    ),
                                    value: TransactionType.expense,
                                    groupValue: _type,
                                    onChanged: (value) {
                                      setState(() {
                                        _type = value!;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // เลือกวันที่
                    Card(
                      elevation: 2,
                      child: ListTile(
                        leading: const Icon(Icons.calendar_today),
                        title: const Text('วันที่ทำรายการ'),
                        subtitle: Text(
                          DateFormat('dd/MM/yyyy').format(_selectedDate),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: const Icon(Icons.edit),
                        onTap: () => _selectDate(context),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // ปุ่มบันทึก
                    ElevatedButton.icon(
                      onPressed: _saveForm,
                      icon: const Icon(Icons.save),
                      label: Text(
                        _editTransaction == null ? 'เพิ่มรายการ' : 'บันทึกการแก้ไข',
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}