import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: FeedBack());
  }
}

class FeedBack extends StatefulWidget {
  const FeedBack({super.key});

  @override
  State<FeedBack> createState() => _FeedBackState();
}

class _FeedBackState extends State<FeedBack> {
  final List<CustomerFeedback> _feedbacks = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedFilter = 'All';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadFeedbackData();
  }

  Future<void> _loadFeedbackData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));

    // Mock data - in real app, this would come from your backend
    setState(() {
      _feedbacks.addAll([
        CustomerFeedback(
          id: '1',
          customerName: 'John Doe',
          customerEmail: 'john@example.com',
          customerPhone: '+1 234 567 8901',
          orderId: 'ORD-1001',
          rating: 5,
          comments: 'Excellent food and service! Will definitely order again.',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          isRead: false,
        ),
        CustomerFeedback(
          id: '2',
          customerName: 'Jane Smith',
          customerEmail: 'jane@example.com',
          customerPhone: '+1 987 654 3210',
          orderId: 'ORD-1002',
          rating: 3,
          comments: 'Food was good but delivery was late by 30 minutes.',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          isRead: true,
        ),
        CustomerFeedback(
          id: '3',
          customerName: 'Robert Johnson',
          customerEmail: 'robert@example.com',
          customerPhone: '+1 555 123 4567',
          orderId: 'ORD-1003',
          rating: 1,
          comments: 'Wrong order delivered. Very disappointed.',
          createdAt: DateTime.now(),
          isRead: false,
        ),
      ]);
      _isLoading = false;
    });
  }

  List<CustomerFeedback> get _filteredFeedback {
    return _feedbacks.where((feedback) {
        final matchesSearch =
            feedback.customerName.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            feedback.comments.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            feedback.orderId.toLowerCase().contains(_searchQuery.toLowerCase());

        final matchesFilter =
            _selectedFilter == 'All' ||
            (_selectedFilter == 'Unread' && !feedback.isRead) ||
            (_selectedFilter == 'Low Rating' && feedback.rating <= 2);

        return matchesSearch && matchesFilter;
      }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Newest first
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0000FF),
        title: const Text(
          'Customer Feedback',
          style: TextStyle(color: Colors.white, fontFamily: "InknutAntiqua"),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadFeedbackData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search feedback...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon:
                        _searchQuery.isNotEmpty
                            ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                            : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _buildFilterChip('All'),
                            _buildFilterChip('Unread'),
                            _buildFilterChip('Low Rating'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child:
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _filteredFeedback.isEmpty
                    ? const Center(
                      child: Text(
                        'No feedback found',
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                    : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 16),
                      itemCount: _filteredFeedback.length,
                      itemBuilder: (context, index) {
                        final feedback = _filteredFeedback[index];
                        return _buildFeedbackCard(feedback);
                      },
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: _selectedFilter == label,
        onSelected: (selected) => setState(() => _selectedFilter = label),
      ),
    );
  }

  Widget _buildFeedbackCard(CustomerFeedback feedback) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showFeedbackDetails(feedback),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    feedback.customerName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      ...List.generate(
                        5,
                        (starIndex) => Icon(
                          starIndex < feedback.rating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                feedback.comments,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[700]),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order #${feedback.orderId}',
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    DateFormat(
                      'MMM dd, yyyy - hh:mm a',
                    ).format(feedback.createdAt),
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
              if (!feedback.isRead)
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'NEW',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFeedbackDetails(CustomerFeedback feedback) {
    if (!feedback.isRead) {
      setState(() {
        feedback.isRead = true;
      });
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person, size: 40, color: Colors.blue[800]),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  feedback.customerName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...List.generate(
                      5,
                      (starIndex) => Icon(
                        starIndex < feedback.rating
                            ? Icons.star
                            : Icons.star_border,
                        color: Colors.amber,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Customer Details',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              _buildDetailRow(Icons.email, feedback.customerEmail),
              _buildDetailRow(Icons.phone, feedback.customerPhone),
              _buildDetailRow(Icons.receipt, 'Order #${feedback.orderId}'),
              _buildDetailRow(
                Icons.access_time,
                DateFormat('MMM dd, yyyy - hh:mm a').format(feedback.createdAt),
              ),
              const SizedBox(height: 24),
              const Text(
                'Feedback Comments',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  feedback.comments,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 16),
          Text(text, style: TextStyle(fontSize: 15, color: Colors.grey[800])),
        ],
      ),
    );
  }
}

class CustomerFeedback {
  final String id;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String orderId;
  final int rating;
  final String comments;
  final DateTime createdAt;
  bool isRead;

  CustomerFeedback({
    required this.id,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.orderId,
    required this.rating,
    required this.comments,
    required this.createdAt,
    this.isRead = false,
  });
}
