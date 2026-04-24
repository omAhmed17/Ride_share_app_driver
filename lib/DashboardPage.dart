import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'bonus_page.dart';
import 'bonus_page_rider.dart';
import 'login_page.dart';
import 'accept_driver.dart';

Future<Map<String, dynamic>> fetchDashboardMetrics() async {
  final db = FirebaseFirestore.instance;
  final currentUser = FirebaseAuth.instance.currentUser;
  
  int totalTrips = 0;
  int activeTrips = 0;
  int totalRiders = 0;
  int totalDrivers = 0;
  double totalRevenue = 0.0;

  try {
    final totalTripsSnap = await db.collection('trips').count().get();
    totalTrips = totalTripsSnap.count ?? 0;
  } catch (e) {
    print("Error fetching totalTrips metrics: $e");
  }

  try {
    final activeTripsSnap = await db.collection('trips')
        .where('status', isEqualTo: 'active')
        .count()
        .get();
    activeTrips = activeTripsSnap.count ?? 0;
  } catch (e) {
    print("Error fetching activeTrips metrics: $e");
  }

  try {
    final totalUsersSnap = await db.collection('users').count().get();
    totalRiders = totalUsersSnap.count ?? 0;
  } catch (e) {
    print("Error fetching totalRiders metrics: $e");
  }

  try {
    final revenueSnap = await db.collection('trips')
        .aggregate(sum('cost')) 
        .get();
    totalRevenue = (revenueSnap.getSum('cost') ?? 0.0).toDouble();
  } catch (e) {
    print("Error fetching totalRevenue metrics: $e");
  }

  try {
    final totalDriversSnap = await db.collection('drivers').count().get();
    totalDrivers = totalDriversSnap.count ?? 0;
  } catch (e) {
    print("Error fetching totalDrivers metrics: $e");
  }

  return {
    'totalTrips': totalTrips,
    'activeTrips': activeTrips,
    'totalRiders': totalRiders,
    'totalDrivers': totalDrivers,
    'totalRevenue': totalRevenue,
  };
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.of(context).size.width >= 1024;
    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              title: const Text("Admin System", style: TextStyle(color: Colors.black)),
              backgroundColor: Colors.white,
              iconTheme: const IconThemeData(color: Colors.black),
              elevation: 0,
            ),
      drawer: isDesktop ? null : const Drawer(child: Sidebar()),
      body: Row(
        children: [
          if (isDesktop)
            const Expanded(
              flex: 2,
              child: Sidebar(),
            ),
          Expanded(
            flex: 10,
            child: Column(
              children: [
                Header(
                  onSearchChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const MetricsRow(),
                        const SizedBox(height: 24),
                        const StatisticsChart(),
                        const SizedBox(height: 24),
                        RecentTripsTable(searchQuery: _searchQuery),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==============================
// 1. SIDEBAR
// ==============================
class Sidebar extends StatefulWidget {
  const Sidebar({Key? key}) : super(key: key);

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  String _activeMenu = "Dashboard";

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2952FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.admin_panel_settings, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Admin System", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Text("Management Portal", style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                )
              ],
            ),
          ),
          _buildMenuItem(Icons.dashboard, "Dashboard"),
          _buildMenuItem(Icons.card_giftcard, "Driver Bonuses"),
          _buildMenuItem(Icons.discount, "Rider Discounts"),
          _buildMenuItem(Icons.verified_user, "Pending Verifications"),
          const Spacer(),
          const Divider(height: 1),
          _buildMenuItem(Icons.logout, "Logout"),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title) {
    bool isActive = _activeMenu == title;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF1B59F8) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            // Close drawer internally if open
            if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
              Navigator.pop(context);
            }
            if (title == "Driver Bonuses") {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BonusPage()));
            } 
            else if (title == "Rider Discounts") {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BonusPageRider()));
            }
            else if (title == "Pending Verifications") {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AcceptDriverPage()));
            }
            else if (title == "Logout") {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            }
            else {
              setState(() {
                _activeMenu = title;
              });
            }
          },
          child: ListTile(
            leading: Icon(icon, color: title == "Logout" ? Colors.red : (isActive ? Colors.white : Colors.grey[700])),
            title: Text(
              title,
              style: TextStyle(
                color: title == "Logout" ? Colors.red : (isActive ? Colors.white : Colors.grey[800]),
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==============================
// 2. HEADER
// ==============================
class Header extends StatelessWidget {
  final Function(String)? onSearchChanged;
  const Header({Key? key, this.onSearchChanged}) : super(key: key);

  String _getUserName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      if (user.displayName != null && user.displayName!.isNotEmpty) {
        return user.displayName!;
      } else if (user.email != null && user.email!.isNotEmpty) {
        return user.email!.split('@')[0];
      }
    }
    return "Admin";
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 600;
    return Container(
      height: 70,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          if (!isMobile) ...[
            const Text("Overview", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(width: 48),
          ],
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: "Search trips...",
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
                onChanged: onSearchChanged,
              ),
            ),
          ),
          const SizedBox(width: 24),
          const NotificationsWidget(),
          const SizedBox(width: 16),
          if (!isMobile) ...[
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(_getUserName(), style: const TextStyle(fontWeight: FontWeight.bold)),
                const Text("System Admin", style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(width: 12),
          ],
          InkWell(
            onTap: () {},
            customBorder: const CircleBorder(),
            child: const CircleAvatar(
              backgroundColor: Colors.blueGrey,
              child: Icon(Icons.person, color: Colors.white),
            ),
          )
        ],
      ),
    );
  }
}

// ==============================
// 3. METRICS ROW
// ==============================
class MetricsRow extends StatefulWidget {
  const MetricsRow({Key? key}) : super(key: key);

  @override
  State<MetricsRow> createState() => _MetricsRowState();
}

class _MetricsRowState extends State<MetricsRow> {
  int _totalTrips = 12840;
  int _activeTrips = 452;
  int _totalRiders = 15200;
  double _totalRevenue = 0.0;
  int _totalDrivers = 12840;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    final metrics = await fetchDashboardMetrics();
    if (mounted) {
      setState(() {
        _totalTrips = metrics['totalTrips'] ?? _totalTrips;
        _totalDrivers = metrics['totalDrivers'] ?? _totalDrivers;
        _activeTrips = metrics['activeTrips'] ?? _activeTrips;
        _totalRiders = metrics['totalRiders'] ?? _totalRiders;
        _totalRevenue = metrics['totalRevenue'] ?? 0.0;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth < 600) {
        return Column(
          children: [
            MetricCard(title: "Total Trips", value: _totalTrips.toString(), percentage: "+12%", isPositive: true, icon: Icons.route, iconColor: Colors.blue),
            const SizedBox(height: 16),
            MetricCard(title: "Total Drivers", value: _totalDrivers.toString(), percentage: "+5%", isPositive: true, icon: Icons.assignment_turned_in, iconColor: Colors.purple),
            const SizedBox(height: 16),
            MetricCard(title: "Total Revenue", value: "\$${_totalRevenue.toStringAsFixed(2)}", percentage: "+18%", isPositive: true, icon: Icons.money, iconColor: Colors.green),
            const SizedBox(height: 16),
            MetricCard(title: "Total Riders", value: _totalRiders.toString(), percentage: "-2%", isPositive: false, icon: Icons.people, iconColor: Colors.orange),
          ],
        );
      } else {
        return Row(
          children: [
            Expanded(child: MetricCard(title: "Total Trips", value: _totalTrips.toString(), percentage: "+12%", isPositive: true, icon: Icons.route, iconColor: Colors.blue)),
            const SizedBox(width: 16),
            Expanded(child: MetricCard(title: "Total Drivers", value: _totalDrivers.toString(), percentage: "+5%", isPositive: true, icon: Icons.people, iconColor: Colors.purple)),
            const SizedBox(width: 16),
            Expanded(child: MetricCard(title: "Total Revenue", value: "\$${_totalRevenue.toStringAsFixed(2)}", percentage: "+18%", isPositive: true, icon: Icons.money, iconColor: Colors.green)),
            const SizedBox(width: 16),
            Expanded(child: MetricCard(title: "Total Riders", value: _totalRiders.toString(), percentage: "-2%", isPositive: false, icon: Icons.people, iconColor: Colors.orange)),
          ],
        );
      }
    });
  }
}

class MetricCard extends StatefulWidget {
  final String title, value, percentage;
  final bool isPositive;
  final IconData icon;
  final Color iconColor;

  const MetricCard({Key? key, required this.title, required this.value, required this.percentage, required this.isPositive, required this.icon, required this.iconColor}) : super(key: key);

  @override
  State<MetricCard> createState() => _MetricCardState();
}

class _MetricCardState extends State<MetricCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, _isHovered ? -5 : 0, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: _isHovered ? widget.iconColor.withOpacity(0.2) : Colors.grey.withOpacity(0.05), 
              blurRadius: _isHovered ? 20 : 10, 
              offset: Offset(0, _isHovered ? 8 : 4)
            )
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: widget.iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Icon(widget.icon, color: widget.iconColor),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: widget.isPositive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                        child: Text(widget.percentage, style: TextStyle(color: widget.isPositive ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(widget.title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(widget.value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==============================
// 4. CHART SECTION (fl_chart)
// ==============================
class StatisticsChart extends StatefulWidget {
  const StatisticsChart({Key? key}) : super(key: key);

  @override
  State<StatisticsChart> createState() => _StatisticsChartState();
}

class _StatisticsChartState extends State<StatisticsChart> {
  bool _isWeekly = true;

  List<FlSpot> _getWeeklySpots(List<QueryDocumentSnapshot> docs) {
    List<double> counts = List.filled(7, 0.0);
    DateTime today = DateTime.now();
    DateTime startOfWeek = DateTime(today.year, today.month, today.day).subtract(Duration(days: today.weekday - 1));
    
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      Timestamp? ts = data['createdAt'] as Timestamp? ?? data['date'] as Timestamp?;
      if (ts != null) {
        DateTime date = ts.toDate();
        if (date.isAfter(startOfWeek) && date.isBefore(today.add(Duration(days: 1)))) {
          counts[date.weekday - 1] += 1.0;
        }
      }
    }
    return List.generate(7, (i) => FlSpot(i.toDouble(), counts[i] == 0 ? 0.01 : counts[i]));
  }

  List<FlSpot> _getMonthlySpots(List<QueryDocumentSnapshot> docs) {
    List<double> counts = List.filled(5, 0.0);
    DateTime today = DateTime.now();
    DateTime startOfMonth = DateTime(today.year, today.month, 1);
    
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      Timestamp? ts = data['createdAt'] as Timestamp? ?? data['date'] as Timestamp?;
      if (ts != null) {
        DateTime date = ts.toDate();
        if (date.isAfter(startOfMonth) && date.isBefore(today.add(Duration(days: 1)))) {
          int weekIndex = (date.day - 1) ~/ 7;
          if (weekIndex >= 5) weekIndex = 4;
          counts[weekIndex] += 1.0;
        }
      }
    }
    return List.generate(5, (i) => FlSpot(i.toDouble(), counts[i] == 0 ? 0.01 : counts[i]));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("System Usage", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("Activity overview", style: TextStyle(color: Colors.grey, fontSize: 14)),
                ],
              ),
              Container(
                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _isWeekly = true),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: _isWeekly ? const Color(0xFF1B59F8) : Colors.transparent, 
                          borderRadius: BorderRadius.circular(8)
                        ),
                        child: Text("Weekly", style: TextStyle(color: _isWeekly ? Colors.white : Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _isWeekly = false),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: !_isWeekly ? const Color(0xFF1B59F8) : Colors.transparent, 
                          borderRadius: BorderRadius.circular(8)
                        ),
                        child: Text("Monthly", style: TextStyle(color: !_isWeekly ? Colors.white : Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 250,
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('ride_requests').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                final docs = snapshot.data!.docs;
                final spots = _isWeekly ? _getWeeklySpots(docs) : _getMonthlySpots(docs);
                
                double maxY = 1.0;
                for (var spot in spots) {
                  if (spot.y > maxY) maxY = spot.y;
                }
                maxY = maxY + (maxY * 0.2);
                if (maxY < 5) maxY = 5.0;

                return LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: maxY,
                    gridData: FlGridData(show: false),
                    lineTouchData: LineTouchData(
                      handleBuiltInTouches: true,
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((LineBarSpot touchedSpot) {
                            return LineTooltipItem(
                              '${touchedSpot.y.toInt()} rides', 
                              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            );
                          }).toList();
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final days = _isWeekly 
                              ? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                              : ['W1', 'W2', 'W3', 'W4', 'W5', '', ''];
                            if (value.toInt() >= 0 && value.toInt() < days.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(days[value.toInt()], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              );
                            }
                            return const Text('');
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: const Color(0xFF1B59F8),
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF1B59F8).withOpacity(0.3),
                              const Color(0xFF1B59F8).withOpacity(0.0),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                );
              }
            ),
          ),
        ],
      ),
    );
  }
}

// ==============================
// 5. RECENT TRIPS TABLE
// ==============================
class RecentTripsTable extends StatefulWidget {
  final String searchQuery;
  const RecentTripsTable({Key? key, this.searchQuery = ""}) : super(key: key);

  @override
  State<RecentTripsTable> createState() => _RecentTripsTableState();
}

class _RecentTripsTableState extends State<RecentTripsTable> {
  bool showAll = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Recent Trips", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {
                  setState(() {
                    showAll = !showAll;
                  });
                },
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF1B59F8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(
                  showAll ? "View Less" : "View all",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          StreamBuilder<QuerySnapshot>(
            stream: showAll
                ? FirebaseFirestore.instance
                    .collection('ride_requests')
                    .orderBy('createdAt', descending: true)
                    .snapshots()
                : FirebaseFirestore.instance
                    .collection('ride_requests')
                    .limit(5)
                    .snapshots(),
              builder: (context, snapshot) {
              
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
                ));
              }

              if (snapshot.hasError) {
                return const Center(child: Text("Error loading trips."));
              }

              final allTrips = snapshot.data?.docs ?? [];
              final trips = allTrips.where((doc) {
                if (widget.searchQuery.isEmpty) return true;
                final data = doc.data() as Map<String, dynamic>;
                final riderName = (data['riderName'] ?? '').toString().toLowerCase();
                final driverName = (data['driverName'] ?? '').toString().toLowerCase();
                final pickup = (data['pickupAddress'] ?? '').toString().toLowerCase();
                final dropoff = (data['dropoffAddress'] ?? '').toString().toLowerCase();
                
                return riderName.contains(widget.searchQuery) ||
                       driverName.contains(widget.searchQuery) ||
                       pickup.contains(widget.searchQuery) ||
                       dropoff.contains(widget.searchQuery);
              }).toList();

              if (trips.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      widget.searchQuery.isEmpty ? "No trips found in database." : "No matching trips found.",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  )
                );
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: constraints.maxWidth > 800 ? constraints.maxWidth : 800,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Expanded(flex: 2, child: Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text("RIDER", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)))),
                              const Expanded(flex: 2, child: Text("DRIVER", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                              const Expanded(flex: 3, child: Text("ROUTE", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                              const Expanded(flex: 2, child: Text("STATUS", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                              const Expanded(flex: 1, child: Text("RATING", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                              const Expanded(flex: 1, child: Text("TIME", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Divider(height: 1),
                          
                          ...trips.map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            
                            final riderName = data['riderName'] ?? 'Unknown';
                            final driverName = data['driverName'] ?? 'Unknown';
                            final route = data['pickupAddress'] ?? data['dropoffAddress'] ?? 'Unknown Route';
                            final status = data['status'] ?? 'pending';
                            final ratingValue = data['rating']?.toString() ?? 'Unknown';
                            
                            var time = '--'; 
                            if (data['createdAt'] != null) {
                              DateTime dateTime = (data['createdAt'] as Timestamp).toDate();
                              String hour = dateTime.hour.toString().padLeft(2, '0');
                              String minute = dateTime.minute.toString().padLeft(2, '0');
                              time = "$hour:$minute";
                            } else if (data['date'] != null) {
                              DateTime dateTime = (data['date'] as Timestamp).toDate();
                              String hour = dateTime.hour.toString().padLeft(2, '0');
                              String minute = dateTime.minute.toString().padLeft(2, '0');
                              time = "$hour:$minute";
                            }
                            Color statusColor = Colors.blue;
                            if (status.toString().toLowerCase() == 'matching') statusColor = Colors.orange;
                            if (status.toString().toLowerCase() == 'completed') statusColor = Colors.green;

                            return Column(
                              children: [
                                _buildTableRow(
                                  riderName, 
                                  driverName, 
                                  route, 
                                  status, 
                                  ratingValue, 
                                  time, 
                                  statusColor, 
                                  Colors.grey[200]!, 
                                  Colors.teal[300]!
                                ),
                                const Divider(height: 1),
                              ],
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(String rider, String driver, String route, String status, String rating, String time, Color statusColor, Color riderColor, Color driverColor) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        hoverColor: Colors.grey.withOpacity(0.05),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    CircleAvatar(radius: 12, backgroundColor: riderColor),
                    const SizedBox(width: 8),
                    Text(rider, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    CircleAvatar(radius: 12, backgroundColor: driverColor),
                    const SizedBox(width: 8),
                    Text(driver, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ),
              Expanded(flex: 3, child: Text(route, style: const TextStyle(color: Colors.grey, fontSize: 13))),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(radius: 3, backgroundColor: statusColor),
                        const SizedBox(width: 6),
                        Text(status, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 1, 
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 14),
                    const SizedBox(width: 4),
                    Text(rating, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ),
              Expanded(flex: 1, child: Text(time, style: const TextStyle(color: Colors.grey, fontSize: 13))),
            ],
          ),
        ),
      ),
    );
  }
}

class AllTripsListView extends StatelessWidget {
  const AllTripsListView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('ride_requests')
          .orderBy('createdAt', descending: true) 
          .snapshots(),
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text("Error loading trips"));
        }

        final trips = snapshot.data?.docs ?? [];

        if (trips.isEmpty) {
          return const Center(child: Text("No trips found"));
        }

        return ListView.builder(
          itemCount: trips.length,
          itemBuilder: (context, index) {
            final data = trips[index].data() as Map<String, dynamic>;

            final rider = data['riderName'] ?? 'Unknown';
            final driver = data['driverName'] ?? 'Searching...';
            final route = data['pickupAddress'] ?? 'Unknown';
            final status = data['status'] ?? 'pending';

            return ListTile(
              leading: const Icon(Icons.route),
              title: Text(rider),
              subtitle: Text(route),
              trailing: Text(status),
            );
          },
        );
      },
    );
  }
}

// ==============================
// 6. NOTIFICATIONS WIDGET
// ==============================
class NotificationsWidget extends StatefulWidget {
  const NotificationsWidget({Key? key}) : super(key: key);

  @override
  _NotificationsWidgetState createState() => _NotificationsWidgetState();
}

class _NotificationsWidgetState extends State<NotificationsWidget> {
  final List<Map<String, dynamic>> _notifications = [];
  bool _isFirstLoadUsers = true;
  bool _isFirstLoadDrivers = true;
  bool _isFirstLoadTrips = true;

  @override
  void initState() {
    super.initState();
    _listenToCollections();
  }

  void _listenToCollections() {
    final db = FirebaseFirestore.instance;
    db.collection('users').snapshots().listen((snapshot) {
      if (_isFirstLoadUsers) {
        _isFirstLoadUsers = false;
        return;
      }
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          _addNotification(
            "New User",
            "A new rider has registered in the system.",
            Icons.person_add,
            Colors.orange,
          );
        }
      }
    });

    db.collection('drivers').snapshots().listen((snapshot) {
      if (_isFirstLoadDrivers) {
        _isFirstLoadDrivers = false;
        return;
      }
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          _addNotification(
            "New Driver",
            "A new driver has registered.",
            Icons.drive_eta,
            Colors.purple,
          );
        }
      }
    });

    db.collection('ride_requests').snapshots().listen((snapshot) {
      if (_isFirstLoadTrips) {
        _isFirstLoadTrips = false;
        return;
      }
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          _addNotification(
            "New Trip",
            "A new ride request was created.",
            Icons.route,
            Colors.blue,
          );
        } else if (change.type == DocumentChangeType.modified) {
          final data = change.doc.data() ?? {};
          final status = data['status']?.toString().toLowerCase();
          if (status == 'completed') {
            _addNotification(
              "Trip Completed",
              "A trip was successfully completed.",
              Icons.check_circle,
              Colors.green,
            );
          } else if (status == 'canceled' || status == 'cancelled') {
             _addNotification(
              "Trip Canceled",
              "A trip request was canceled.",
              Icons.cancel,
              Colors.red,
            );
          }
        }
      }
    });
  }

  void _addNotification(String title, String subtitle, IconData icon, Color color) {
    if (!mounted) return;
    setState(() {
      _notifications.insert(0, {
        'title': title,
        'subtitle': subtitle,
        'icon': icon,
        'color': color,
        'time': DateTime.now(),
        'isRead': false,
      });
      if (_notifications.length > 20) {
        _notifications.removeLast();
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(title),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int unreadCount = _notifications.where((n) => !(n['isRead'] as bool)).length;

    return PopupMenuButton<int>(
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_none, color: Colors.grey),
          if (unreadCount > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 14,
                  minHeight: 14,
                ),
                child: Text(
                  '$unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
      offset: const Offset(0, 40),
      onSelected: (value) {
        if (value == -1) {
           setState(() {
              for (var n in _notifications) {
                 n['isRead'] = true;
              }
           });
        }
      },
      itemBuilder: (context) {
        List<PopupMenuEntry<int>> items = [];
        
        items.add(
          PopupMenuItem<int>(
            value: -1,
            child: Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 const Text("Notifications", style: TextStyle(fontWeight: FontWeight.bold)),
                 if (unreadCount > 0)
                   const Text("Mark all read", style: TextStyle(color: Colors.blue, fontSize: 12)),
               ],
            ),
          ),
        );
        items.add(const PopupMenuDivider());

        if (_notifications.isEmpty) {
          items.add(
            const PopupMenuItem<int>(
              value: 0,
              enabled: false,
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: Text("No new notifications", style: TextStyle(color: Colors.grey)),
              ),
            ),
          );
        } else {
          for (int i = 0; i < _notifications.length; i++) {
            final n = _notifications[i];
            items.add(
              PopupMenuItem<int>(
                value: i,
                enabled: false, 
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: (n['color'] as Color).withOpacity(0.2),
                    child: Icon(n['icon'] as IconData, color: n['color'] as Color, size: 18),
                  ),
                  title: Text(n['title'], style: TextStyle(fontWeight: (n['isRead'] as bool) ? FontWeight.normal : FontWeight.bold, fontSize: 14)),
                  subtitle: Text(n['subtitle'], style: const TextStyle(fontSize: 12)),
                ),
              ),
            );
          }
        }
        return items;
      },
    );
  }
}