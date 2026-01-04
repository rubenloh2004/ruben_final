import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

// --- 全域變數：用來存使用者的訂單紀錄 ---
List<MysteryBag> myOrders = [];

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food Rescuer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      // App 一打開先顯示登入頁
      home: const LoginPage(),
    );
  }
}

// --- 登入頁面 (Login Page) - 極簡版 ---
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center, // 垂直置中
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.lunch_dining, size: 100, color: Colors.orange),
              const SizedBox(height: 20),
              const Text(
                'SaveEat',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              const Text(
                '拯救美食，只要銅板價',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 50),

              // 帳號輸入框
              TextField(
                decoration: InputDecoration(
                  labelText: '學校信箱 / 帳號',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),

              // 密碼輸入框
              TextField(
                obscureText: true,
                decoration: InputDecoration(
                  labelText: '密碼',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),

              const SizedBox(height: 30),

              // 登入按鈕 (這是唯一能按的)
              ElevatedButton(
                onPressed: () {
                  // 登入成功，跳轉到首頁
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const HomePage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('登入', style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 主畫面容器 (HomePage) ---
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0; // 0=商店, 1=紀錄, 2=個人

  final List<Widget> _pages = [
    const StorePage(),
    const HistoryPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SaveEat 惜食福袋'),
        backgroundColor: Colors.orange.shade100,
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: '搶購',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: '訂單',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}

// --- 商店列表頁 (StorePage) ---
class StorePage extends StatefulWidget {
  const StorePage({super.key});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  String selectedCategory = '全部';
  final List<String> categories = ['全部', '便當', '麵包', '甜點'];

  @override
  Widget build(BuildContext context) {
    final displayBags = selectedCategory == '全部'
        ? bags
        : bags.where((bag) => bag.category == selectedCategory).toList();

    return Column(
      children: [
        // 分類按鈕區
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = selectedCategory == category;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  selectedColor: Colors.orange.shade200,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black : Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (bool selected) {
                    if (selected) {
                      setState(() {
                        selectedCategory = category;
                      });
                    }
                  },
                ),
              );
            },
          ),
        ),

        // 商品列表區
        Expanded(
          child: ListView.builder(
            itemCount: displayBags.length,
            padding: const EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final bag = displayBags[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                      child: Image.network(
                        bag.imageUrl,
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(height: 150, color: Colors.grey, child: const Icon(Icons.broken_image));
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(bag.storeName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                        color: Colors.orange.shade50,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: Colors.orange.shade200)
                                    ),
                                    child: Text(bag.category, style: TextStyle(fontSize: 12, color: Colors.orange[800])),
                                  )
                                ],
                              ),
                              bag.stock < 3 && bag.stock > 0
                                  ? const Text('剩餘少量!', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
                                  : Text('剩餘: ${bag.stock}'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text('\$${bag.originalPrice}',
                                  style: const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey)),
                              const SizedBox(width: 10),
                              Text('\$${bag.price}',
                                  style: const TextStyle(fontSize: 22, color: Colors.orange, fontWeight: FontWeight.bold)),
                              const Spacer(),
                              ElevatedButton(
                                onPressed: bag.stock > 0 ? () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DetailPage(bag: bag),
                                    ),
                                  );
                                } : null,
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                                child: const Text('搶購', style: TextStyle(color: Colors.white)),
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// --- 歷史訂單頁面 (History Page) ---
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (myOrders.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey),
            SizedBox(height: 10),
            Text('還沒有訂單喔！快去搶購吧', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: myOrders.length,
      padding: const EdgeInsets.all(10),
      itemBuilder: (context, index) {
        final bag = myOrders[myOrders.length - 1 - index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(bag.imageUrl, width: 60, height: 60, fit: BoxFit.cover),
            ),
            title: Text(bag.storeName, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('取餐時間: 20:00-22:00'),
            trailing: const Icon(Icons.qr_code, color: Colors.orange),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => OrderSuccessPage(bag: bag)),
              );
            },
          ),
        );
      },
    );
  }
}

// --- 詳情頁面 (Detail Page) ---
class DetailPage extends StatelessWidget {
  final MysteryBag bag;

  const DetailPage({super.key, required this.bag});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(bag.storeName),
        backgroundColor: Colors.orange.shade100,
      ),
      body: Column(
        children: [
          Image.network(
            bag.imageUrl,
            height: 250,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                Container(height: 250, color: Colors.grey, child: const Icon(Icons.broken_image)),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('惜食福袋', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey[800])),
                      Text('\$${bag.price}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.orange)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text('原價 \$${bag.originalPrice}', style: const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey, fontSize: 16)),
                  const SizedBox(height: 20),
                  const Text('內容物說明：', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    '這是一個驚喜盲盒！內容物包含 ${bag.storeName} 當日新鮮製作但未售出的美味食品。可能包含麵包、便當或小菜，依現場狀況而定。',
                    style: TextStyle(fontSize: 16, color: Colors.grey[700], height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.access_time_filled, color: Colors.orange),
                        SizedBox(width: 10),
                        Expanded(child: Text('請於今晚 20:00 - 22:00 前往店家取餐，逾時不候。', style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: ElevatedButton(
            onPressed: () {
              myOrders.add(bag);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderSuccessPage(bag: bag),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text('立即搶購', style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}

// --- 訂單完成頁 (Order Success Page) ---
class OrderSuccessPage extends StatelessWidget {
  final MysteryBag bag;

  const OrderSuccessPage({super.key, required this.bag});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('訂單完成'),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 20),
            const Text('搶購成功！', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('請出示此畫面給店家核銷', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, spreadRadius: 5),
                ],
              ),
              child: Column(
                children: [
                  Text(bag.storeName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  QrImageView(
                    data: '${bag.storeName}-${bag.price}-${DateTime.now()}',
                    version: QrVersions.auto,
                    size: 200.0,
                  ),
                  const SizedBox(height: 10),
                  const Text('訂單編號: #20240520-A1', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 50),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                backgroundColor: Colors.orange,
              ),
              child: const Text('回到首頁', style: TextStyle(color: Colors.white, fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 個人中心頁面 (Profile Page) - 極簡版 ---
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 30),
          // 1. 頭像與名稱
          const CircleAvatar(
            radius: 50,
            backgroundImage: NetworkImage('https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200'),
          ),
          const SizedBox(height: 15),
          const Text('王小明', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const Text('學校信箱: student@univ.edu.tw', style: TextStyle(color: Colors.grey)),

          const SizedBox(height: 30),

          // 2. 錢包與點數卡片 (這個留著，因為它不需要點擊，看起來很豐富)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatColumn('剩餘點數', '150'),
                  Container(height: 40, width: 1, color: Colors.white54),
                  _buildStatColumn('已拯救', '5 餐'),
                  Container(height: 40, width: 1, color: Colors.white54),
                  _buildStatColumn('優惠券', '2 張'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 50),

          // 3. 登出按鈕 (刪除了中間所有沒用的選單)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                        (route) => false,
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text('登出帳號'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
      ],
    );
  }
}

// --- 資料模型 (Model) ---
class MysteryBag {
  final String storeName;
  final String imageUrl;
  final int originalPrice;
  final int price;
  final int stock;
  final String category;

  MysteryBag({
    required this.storeName,
    required this.imageUrl,
    required this.originalPrice,
    required this.price,
    required this.stock,
    required this.category,
  });
}

// 假資料
List<MysteryBag> bags = [
  MysteryBag(
    storeName: '幸福麵包坊',
    imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400',
    originalPrice: 200,
    price: 89,
    stock: 2,
    category: '麵包',
  ),
  MysteryBag(
    storeName: '阿婆壽司',
    imageUrl: 'https://images.unsplash.com/photo-1553621042-f6e147245754?w=400',
    originalPrice: 150,
    price: 60,
    stock: 5,
    category: '便當',
  ),
  MysteryBag(
    storeName: '豪華便當店',
    imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400',
    originalPrice: 180,
    price: 99,
    stock: 0,
    category: '便當',
  ),
  MysteryBag(
    storeName: '甜心蛋糕',
    imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=400',
    originalPrice: 120,
    price: 50,
    stock: 8,
    category: '甜點',
  ),
  MysteryBag(
    storeName: '健康沙拉',
    imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
    originalPrice: 250,
    price: 100,
    stock: 3,
    category: '便當',
  ),
];