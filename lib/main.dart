
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HomeBill Organizer',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF4F6FA),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  } 
}

class Bill {
  String name;
  String category;
  double amount;
  DateTime dueDate;
  bool isPaid;

  Bill({
    required this.name,
    required this.category,
    required this.amount,
    required this.dueDate,
    this.isPaid = false,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Bill> bills = [];

  String getUrgency(Bill bill) {
    if (bill.isPaid) {
      return 'PAID';
    }

    DateTime today = DateTime.now();
    DateTime due = DateTime(
      bill.dueDate.year,
      bill.dueDate.month,
      bill.dueDate.day,
    );

    DateTime currentDate = DateTime(
      today.year,
      today.month,
      today.day,
    );

    int daysLeft = due.difference(currentDate).inDays;

    if (daysLeft < 0) {
      return 'OVERDUE';
    } else if (daysLeft == 0) {
      return 'DUE TODAY';
    } else if (daysLeft <= 3) {
      return 'DUE SOON';
    } else {
      return 'UPCOMING';
    }
  }

  Color getUrgencyColor(String urgency) {
    if (urgency == 'OVERDUE') {
      return Colors.red;
    } else if (urgency == 'DUE TODAY') {
      return Colors.deepOrange;
    } else if (urgency == 'DUE SOON') {
      return Colors.orange;
    } else if (urgency == 'PAID') {
      return Colors.green;
    } else {
      return Colors.blue;
    }
  }

  double getTotalBills() {
    double total = 0;

    for (Bill bill in bills) {
      if (!bill.isPaid) {
        total += bill.amount;
      }
    }

    return total;
  }

  int getUrgentBills() {
    int count = 0;

    for (Bill bill in bills) {
      String urgency = getUrgency(bill);

      if (urgency == 'OVERDUE' ||
          urgency == 'DUE TODAY' ||
          urgency == 'DUE SOON') {
        count++;
      }
    }

    return count;
  }

  void addBill() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();

    String selectedCategory = 'Electricity';
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add New Bill'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Bill Name',
                        hintText: 'Example: Monthly Electric Bill',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        'Electricity',
                        'Water',
                        'Internet',
                        'Rent',
                        'Other',
                      ].map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedCategory = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount (PHP)',
                        hintText: 'Example: 1500',
                        prefixText: '₱ ',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_month),
                        label: Text(
                          'Due Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        ),
                        onPressed: () async {
                          DateTime? date = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );

                          if (date != null) {
                            setDialogState(() {
                              selectedDate = date;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    String name = nameController.text.trim();
                    double? amount = double.tryParse(
                      amountController.text,
                    );

                    if (name.isEmpty ||
                        amount == null ||
                        amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Enter a bill name and a valid amount.',
                          ),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      bills.add(
                        Bill(
                          name: name,
                          category: selectedCategory,
                          amount: amount,
                          dueDate: selectedDate,
                        ),
                      );
                    });

                    Navigator.pop(context);
                  },
                  child: const Text('Save Bill'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void togglePaid(int index) {
    setState(() {
      bills[index].isPaid = !bills[index].isPaid;
    });
  }

  void deleteBill(int index) {
    setState(() {
      bills.removeAt(index);
    });
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'HomeBill Organizer',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF173B67),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFF173B67),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Household Expenses',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₱ ${getTotalBills().toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Total Unpaid Bills',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: dashboardCard(
                        'Total Bills',
                        '${bills.length}',
                        Icons.receipt_long,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: dashboardCard(
                        'Urgent Bills',
                        '${getUrgentBills()}',
                        Icons.warning_amber,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Bills',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${bills.length} Records',
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: bills.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 65,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'No bills added yet.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          'Tap + to add your first bill.',
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                    ),
                    itemCount: bills.length,
                    itemBuilder: (context, index) {
                      Bill bill = bills[index];
                      String urgency = getUrgency(bill);
                      Color urgencyColor =
                          getUrgencyColor(urgency);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor:
                                        Colors.blue.shade50,
                                    child: Icon(
                                      bill.category == 'Water'
                                          ? Icons.water_drop
                                          : bill.category == 'Electricity'
                                              ? Icons.bolt
                                              : bill.category == 'Internet'
                                                  ? Icons.wifi
                                                  : bill.category == 'Rent'
                                                      ? Icons.home
                                                      : Icons.receipt,
                                      color: Colors.blue,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          bill.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          bill.category,
                                          style: const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      deleteBill(index);
                                    },
                                  ),
                                ],
                              ),
                              const Divider(height: 25),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Amount',
                                    style: TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    '₱ ${bill.amount.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        size: 16,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Due: ${formatDate(bill.dueDate)}',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: urgencyColor.withOpacity(0.12),
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      urgency,
                                      style: TextStyle(
                                        color: urgencyColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () {
                                    togglePaid(index);
                                  },
                                  icon: Icon(
                                    bill.isPaid
                                        ? Icons.undo
                                        : Icons.check_circle_outline,
                                  ),
                                  label: Text(
                                    bill.isPaid
                                        ? 'Mark as Unpaid'
                                        : 'Mark as Paid',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addBill,
        backgroundColor: const Color(0xFF173B67),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Bill'),
      ),
    );
  }

  Widget dashboardCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 25,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
