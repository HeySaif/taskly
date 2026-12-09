import 'package:flutter/material.dart';

const kOrange = Color(0xFFC6601F);
const kBackground = Color(0xFFFBF8F4);
const kBeige = Color(0xFFEADCC8);
const kDarkTeal = Color(0xFF0F3D3E);
const kMediumTeal = Color(0xFF2E6F73);
const kDarkText = Color(0xFF0A0F14);

// One shared soft shadow so every card looks consistent.
const softShadow = [
  BoxShadow(
    color: Color(0x0D000000), // black at ~5% opacity
    blurRadius: 10,
    offset: Offset(0, 4),
  ),
];


class CustomerProfile {
  final String? name; // null for a new user
  final String? profileImageURL; // null if no photo
  final String city;
  final int unreadNotifications; // 0 = no dot on the bell

  const CustomerProfile({
    this.name,
    this.profileImageURL,
    this.city = 'Islamabad',
    this.unreadNotifications = 0,
  });
}

class ServiceItem {
  final String title;
  final String price;
  final String badge; // TOP RATED, FAST...
  final String category; // used by the category chips
  final IconData icon; // fallback when there is no image
  final String? imageUrl; // later: image from Supabase/Firebase storage

  const ServiceItem({
    required this.title,
    required this.price,
    required this.badge,
    required this.category,
    required this.icon,
    this.imageUrl,
  });
}


const fakeCustomer = CustomerProfile(
  name: 'Alizey',
  city: 'Islamabad',
  unreadNotifications: 2,
);

const fakeServices = [
  ServiceItem(
    title: 'Electrician',
    price: 'Rs. 1,500',
    badge: 'TOP RATED',
    category: 'Electrician',
    icon: Icons.electrical_services_rounded,
  ),
  ServiceItem(
    title: 'Plumber',
    price: 'Rs. 1,200',
    badge: 'FAST',
    category: 'Plumber',
    icon: Icons.plumbing_rounded,
  ),
  ServiceItem(
    title: 'AC Repair',
    price: 'Rs. 2,500',
    badge: 'POPULAR',
    category: 'AC Repair',
    icon: Icons.ac_unit_rounded,
  ),
  ServiceItem(
    title: 'Carpenter',
    price: 'Rs. 1,800',
    badge: 'VERIFIED',
    category: 'Carpenter',
    icon: Icons.handyman_rounded,
  ),
];


class CustomerHome extends StatefulWidget {
  const CustomerHome({super.key});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {

  String selectedCategory = 'All';
  String searchQuery = '';
  int currentTab = 0;

  final categories = ['All', 'Electrician', 'Plumber', 'AC Repair', 'Carpenter'];


  List<ServiceItem> get filteredServices {
    return fakeServices.where((s) {
      final matchesCategory =
          selectedCategory == 'All' || s.category == selectedCategory;
      final matchesSearch =
      s.title.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: _buildAppBar(fakeCustomer),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchRow(),
            const SizedBox(height: 20),
            _buildPostJobBanner(fakeCustomer.city),
            const SizedBox(height: 24),
            _buildCategoryHeader(),
            const SizedBox(height: 12),
            _buildCategoryChips(),
            const SizedBox(height: 20),
            _buildServicesGrid(filteredServices),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }


  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning ';
    if (hour < 17) return 'Good Afternoon ';
    return 'Good Evening ';
  }

  PreferredSizeWidget _buildAppBar(CustomerProfile customer) {
    final displayName =
    (customer.name != null && customer.name!.trim().isNotEmpty)
        ? customer.name!
        : 'Guest';
    final hasPhoto = customer.profileImageURL != null &&
        customer.profileImageURL!.trim().isNotEmpty;

    return AppBar(
      backgroundColor: kBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false, // no back arrow
      toolbarHeight: 72,
      titleSpacing: 20,
      title: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: kBeige,
            backgroundImage:
            hasPhoto ? NetworkImage(customer.profileImageURL!) : null,
            child: hasPhoto ? null : const Icon(Icons.person, color: kOrange),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                displayName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: kDarkText,
                ),
              ),
              Text(
                _greeting(),
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: softShadow,
            ),
            child: Stack(
              children: [
                IconButton(
                  onPressed: () {
                    // TODO: open notifications screen
                  },
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.black87,
                  ),
                ),
                // The orange dot only exists when there are unread items
                if (customer.unreadNotifications > 0)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: kOrange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildSearchRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: softShadow,
            ),
            child: TextField(
              onChanged: (value) {
                setState(() => searchQuery = value);
              },
              decoration: const InputDecoration(
                hintText: 'Search services...',
                hintStyle: TextStyle(color: Colors.black45, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: Colors.black45),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: softShadow,
          ),
          child: IconButton(
            onPressed: () {
              // TODO: voice search
            },
            icon: const Icon(Icons.mic_none_rounded, color: kOrange),
          ),
        ),
      ],
    );
  }


  Widget _buildPostJobBanner(String city) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF9E6D4), Color(0xFFFBEFE3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: softShadow,
      ),
      child: Row(
        children: [
          // LEFT: text + button
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$city • Same Day', // city comes from the profile
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: kOrange,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Post a Job',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kDarkText,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Verified Pros in 10 mins',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    // TODO: go to Post Job screen
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kOrange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const StadiumBorder(), // fully rounded ends
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    'Post Now',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // RIGHT: picture box (swap the icon for Image.asset later)
          Expanded(
            flex: 2,
            child: Container(
              height: 125,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.engineering_rounded,
                size: 64,
                color: kMediumTeal,
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildCategoryHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Categories',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: kDarkText,
          ),
        ),
        GestureDetector(
          onTap: () {
            // TODO: go to all categories screen
          },
          child: const Text(
            'See all',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: kOrange,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal, // sideways scrolling
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selectedCategory;

          return GestureDetector(
            onTap: () {
              setState(() => selectedCategory = category);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? kOrange : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: softShadow,
              ),
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : kDarkText,
                ),
              ),
            ),
          );
        },
      ),
    );
  }


  Widget _buildServicesGrid(List<ServiceItem> items) {
    // Nothing matched the search/category
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            'No matching services found.',
            style: TextStyle(color: Colors.black54),
          ),
        ),
      );
    }

    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true, // grid takes only the height it needs
      physics: const NeverScrollableScrollPhysics(), // page scrolls, not grid
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.85, // card is slightly taller than wide
      ),
      itemBuilder: (context, index) => _buildServiceCard(items[index]),
    );
  }

  Widget _buildServiceCard(ServiceItem item) {
    final hasImage = item.imageUrl != null && item.imageUrl!.isNotEmpty;

    return GestureDetector(
      onTap: () {
        // TODO: open Post Job with item.category pre-selected
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TOP: picture area with the badge on top of it
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0x66EADCC8),
                      borderRadius: BorderRadius.circular(14),
                      image: hasImage
                          ? DecorationImage(
                        image: NetworkImage(item.imageUrl!),
                        fit: BoxFit.cover,
                      )
                          : null,
                    ),
                    child: hasImage
                        ? null
                        : Center(
                      child: Icon(
                        item.icon,
                        size: 50,
                        color: kMediumTeal,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: kDarkTeal,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // BOTTOM: title + price on left, orange arrow on right
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: kDarkText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.price,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: kOrange,
                      ),
                    ),
                  ],
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: kOrange,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BottomNavigationBar(
          currentIndex: currentTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: kOrange,
          unselectedItemColor: Colors.black45,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          onTap: (index) {
            setState(() => currentTab = index);
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline_rounded),
              label: 'Post Job',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              label: 'Preview',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              label: 'Chat',
            ),
          ],
        ),
      ),
    );
  }
}