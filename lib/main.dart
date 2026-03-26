import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: UserPage(),
    );
  }
}

class UserPage extends StatefulWidget {
  @override
  _UserPageState createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  List users = [];
  List filteredUsers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future fetchUsers() async {
    setState(() => isLoading = true);

    final response = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/users'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        users = data;
        filteredUsers = data;
        isLoading = false;
      });
    }
  }

  // SEARCH FUNCTION
  void searchUser(String query) {
    final results = users.where((user) {
      final name = user['name'].toLowerCase();
      return name.contains(query.toLowerCase());
    }).toList();

    setState(() {
      filteredUsers = results;
    });
  }

  // UI CARD MODERN
  Widget userCard(user) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          colors: [Colors.indigo.shade400, Colors.indigo.shade200],
        ),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0, 3)),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: Colors.white,
          child: Text(user['name'][0], style: TextStyle(color: Colors.indigo)),
        ),
        title: Text(
          user['name'],
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(user['email'], style: TextStyle(color: Colors.white70)),
        trailing: Icon(Icons.arrow_forward_ios, color: Colors.white),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailPage(user: user)),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("User Explorer"), centerTitle: true),
      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: EdgeInsets.all(10),
            child: TextField(
              onChanged: searchUser,
              decoration: InputDecoration(
                hintText: "Search user...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          // LIST + REFRESH
          Expanded(
            child: RefreshIndicator(
              onRefresh: fetchUsers,
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: filteredUsers.length,
                      itemBuilder: (context, index) {
                        return userCard(filteredUsers[index]);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================= DETAIL PAGE =================
class DetailPage extends StatelessWidget {
  final Map user;

  DetailPage({required this.user});

  Widget infoTile(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Text("$title: $value"),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Detail User")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(radius: 35, child: Text(user['name'][0])),
                ),
                SizedBox(height: 10),

                Center(
                  child: Text(
                    user['name'],
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),

                Divider(),

                infoTile("Username", user['username']),
                infoTile("Email", user['email']),
                infoTile("Phone", user['phone']),
                infoTile("Website", user['website']),

                Divider(),

                Text("Address", style: TextStyle(fontWeight: FontWeight.bold)),
                infoTile("Street", user['address']['street']),
                infoTile("City", user['address']['city']),
                infoTile("Zipcode", user['address']['zipcode']),

                Divider(),

                Text("Company", style: TextStyle(fontWeight: FontWeight.bold)),
                infoTile("Name", user['company']['name']),
                infoTile("CatchPhrase", user['company']['catchPhrase']),
                infoTile("BS", user['company']['bs']),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
