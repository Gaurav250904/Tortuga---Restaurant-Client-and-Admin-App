import 'package:flutter/material.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: ManageStaff());
  }
}

// models/staff.dart
class Staff {
  final String id;
  final String name;
  final String email;
  final String role;
  final String department;
  final DateTime joinDate;
  final String? phone;
  final String? profileImage;

  Staff({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    required this.joinDate,
    this.phone,
    this.profileImage,
  });

  Staff copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? department,
    DateTime? joinDate,
    String? phone,
    String? profileImage,
  }) {
    return Staff(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      department: department ?? this.department,
      joinDate: joinDate ?? this.joinDate,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
    );
  }
}

class ManageStaff extends StatefulWidget {
  const ManageStaff({super.key});

  @override
  State<ManageStaff> createState() => _ManageStaffState();
}

class _ManageStaffState extends State<ManageStaff>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<Staff> _staffList = [
    Staff(
      id: 'EMP001',
      name: 'Rovin',
      email: 'rovinchetty@tortuga.com',
      role: 'Cashier',
      department: 'Front-of-House (FOH)',
      joinDate: DateTime(2022, 1, 15),
      phone: '+1234567890',
    ),
    Staff(
      id: 'EMP002',
      name: 'Royan Chetty',
      email: 'royanchetty@tortuga.com',
      role: 'Chef',
      department: 'Back-of-House (BOH)',
      joinDate: DateTime(2021, 8, 22),
      phone: '+1987654321',
    ),
  ];

  final List<String> _roles = [
    'Developer',
    'Designer',
    'Manager',
    'HR',
    'Accountant',
    'Marketing',
  ];
  final List<String> _departments = [
    'IT',
    'Creative',
    'Management',
    'Human Resources',
    'Finance',
    'Marketing',
  ];

  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _selectedRole;
  String? _selectedDepartment;
  Staff? _editingStaff;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _selectedRole = null;
    _selectedDepartment = null;
    _editingStaff = null;
  }

  void _editStaff(Staff staff) {
    setState(() {
      _editingStaff = staff;
      _nameController.text = staff.name;
      _emailController.text = staff.email;
      _phoneController.text = staff.phone ?? '';
      _selectedRole = staff.role;
      _selectedDepartment = staff.department;
      _tabController.animateTo(1); // Switch to form tab
    });
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final staff = Staff(
        id:
            _editingStaff?.id ??
            'EMP${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        name: _nameController.text,
        email: _emailController.text,
        role: _selectedRole!,
        department: _selectedDepartment!,
        joinDate: _editingStaff?.joinDate ?? DateTime.now(),
        phone: _phoneController.text.isNotEmpty ? _phoneController.text : null,
      );

      setState(() {
        if (_editingStaff != null) {
          // Update existing staff
          final index = _staffList.indexWhere((s) => s.id == _editingStaff!.id);
          _staffList[index] = staff;
        } else {
          // Add new staff
          _staffList.add(staff);
        }
        _resetForm();
        _tabController.animateTo(0); // Switch back to list view
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _editingStaff != null ? 'Staff updated' : 'Staff added',
          ),
        ),
      );
    }
  }

  void _deleteStaff(String staffId) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Confirm Delete'),
            content: const Text(
              'Are you sure you want to remove this staff member?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _staffList.removeWhere((staff) => staff.id == staffId);
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Staff member removed')),
                  );
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0000FF),
        title: const Text('Manage Staff'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white, // Underline indicator color
          labelColor: Colors.white, // Selected tab text color
          unselectedLabelColor: Colors.white.withOpacity(
            0.6,
          ), // Unselected tab text color
          tabs: const [
            Tab(
              icon: Icon(Icons.list, color: Colors.white),
              text: 'Staff List',
            ),
            Tab(
              icon: Icon(Icons.person_add, color: Colors.white),
              text: 'Add/Edit Staff',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Staff List Tab
          _buildStaffList(),
          // Add/Edit Staff Tab
          _buildStaffForm(),
        ],
      ),
    );
  }

  Widget _buildStaffList() {
    return _staffList.isEmpty
        ? const Center(child: Text('No staff members found'))
        : ListView.builder(
          itemCount: _staffList.length,
          itemBuilder: (context, index) {
            final staff = _staffList[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade100,
                  child: Text(staff.name[0]),
                ),
                title: Text(staff.name),
                subtitle: Text('${staff.role} • ${staff.department}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () => _editStaff(staff),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 20),
                      onPressed: () => _deleteStaff(staff.id),
                    ),
                  ],
                ),
                onTap: () => _showStaffDetails(context, staff),
              ),
            );
          },
        );
  }

  Widget _buildStaffForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _editingStaff != null ? 'Edit Staff Member' : 'Add New Staff',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter staff name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedRole,
              decoration: const InputDecoration(
                labelText: 'Role',
                prefixIcon: Icon(Icons.work),
              ),
              items:
                  _roles.map((role) {
                    return DropdownMenuItem(value: role, child: Text(role));
                  }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedRole = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a role';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedDepartment,
              decoration: const InputDecoration(
                labelText: 'Department',
                prefixIcon: Icon(Icons.business),
              ),
              items:
                  _departments.map((dept) {
                    return DropdownMenuItem(value: dept, child: Text(dept));
                  }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDepartment = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a department';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone (Optional)',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      _editingStaff != null ? 'Update Staff' : 'Add Staff',
                    ),
                  ),
                ),
                if (_editingStaff != null) ...[
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      _resetForm();
                      _tabController.animateTo(0);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Cancel'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showStaffDetails(BuildContext context, Staff staff) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.blue.shade100,
                  child: Text(
                    staff.name[0],
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildDetailRow('Staff ID', staff.id),
              _buildDetailRow('Name', staff.name),
              _buildDetailRow('Email', staff.email),
              _buildDetailRow('Role', staff.role),
              _buildDetailRow('Department', staff.department),
              _buildDetailRow(
                'Join Date',
                '${staff.joinDate.day}/${staff.joinDate.month}/${staff.joinDate.year}',
              ),
              if (staff.phone != null) _buildDetailRow('Phone', staff.phone!),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _editStaff(staff);
                    },
                    child: const Text('Edit'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _deleteStaff(staff.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade100,
                      foregroundColor: Colors.red,
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
