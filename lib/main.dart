import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


void main() {
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab7',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomePage(title: 'Posts'),
    );
  }
}



class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title});
  final String title;

  @override
  State<HomePage> createState() => _HomePageState();
}


class _HomePageState extends State<HomePage> {

  List posts = [];
  bool loading = true;
  String? errText;


  @override
  void initState() {
    super.initState();
    getPosts();
  }


  Future<void> getPosts() async {
    setState(() {
      loading = true;
      errText = null;
    });

    try {
      final res = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts'));
      if (res.statusCode == 200) {
        var d = jsonDecode(res.body);
        setState(() {
          posts = d;
          loading = false;
        });
      } else {
        setState(() {
          errText = 'Error ${res.statusCode}';
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        errText = e.toString();
        loading = false;
      });
    }
  }


  void openDetails(Map p) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsPage(post: p)),
    );
  }

  void openForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PostForm()),
    );
  }

  void openCurrency() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CurrencyPage()),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),

        actions: [
          IconButton(onPressed: openForm, icon: const Icon(Icons.add)),
          IconButton(onPressed: openCurrency, icon: const Icon(Icons.money)),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errText != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(errText!),
                      const SizedBox(height: 10),
                      ElevatedButton(onPressed: getPosts, child: const Text('Retry')),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, i) {
                    var p = posts[i];
                    return ListTile(
                      title: Text(p['title']),
                      onTap: () => openDetails(p),
                    );
                  },
                ),
    );
  }
}



class DetailsPage extends StatelessWidget {
  final Map post;
  const DetailsPage({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Details')),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(post['title'], 
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(post['body']),
          ],
        ),
      ),
    );
  }
}



class PostForm extends StatefulWidget {
  const PostForm({super.key});

  @override
  State<PostForm> createState() => _PostFormState();
}

class _PostFormState extends State<PostForm> {

  final t1 = TextEditingController();
  final t2 = TextEditingController();
  bool sending = false;


  Future<void> sendPost() async {
    setState(() {
      sending = true;
    });

    try {
      final res = await http.post(
        Uri.parse('https://reqres.in/api/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'title': t1.text, 'body': t2.text}),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post submitted successfully.')),
        );
        t1.clear();
        t2.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error ${res.statusCode}')),
        );
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    setState(() {
      sending = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Post')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(controller: t1, decoration: const InputDecoration(labelText: 'Title')),

            const SizedBox(height: 10),

            TextField(controller: t2, decoration: const InputDecoration(labelText: 'Body')),

            const SizedBox(height: 20),

            sending
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: sendPost, child: const Text('Submit')),
          ],
        ),
      ),
    );
  }
}



class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}


class _CurrencyPageState extends State<CurrencyPage> {

  final dCtrl = TextEditingController();
  final cCtrl = TextEditingController();

  bool load = false;
  List data = [];
  String? err;


  Future<void> getRates() async {
    String date = dCtrl.text.trim();
    String code = cCtrl.text.trim().toUpperCase();

    String url = 'https://cbu.uz/ru/arkhiv-kursov-valyut/json/';
    if (date.isNotEmpty && code.isNotEmpty && code != 'ALL') {
      url = 'https://cbu.uz/ru/arkhiv-kursov-valyut/json/$code/$date/';
    } else if (date.isNotEmpty && (code == 'ALL' || code.isEmpty)) {
      url = 'https://cbu.uz/ru/arkhiv-kursov-valyut/json/all/$date/';
    }

    setState(() {
      load = true;
      data = [];
      err = null;
    });

    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        setState(() {
          data = jsonDecode(res.body);
          load = false;
        });
      } else {
        setState(() {
          err = 'Error ${res.statusCode}';
          load = false;
        });
      }
    } catch (e) {
      setState(() {
        err = e.toString();
        load = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Currency Rates')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            TextField(controller: dCtrl, 
              decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)')),

            const SizedBox(height: 10),

            TextField(controller: cCtrl, 
              decoration: const InputDecoration(labelText: 'Code (USD, RUB, ALL)')),

            const SizedBox(height: 15),

            ElevatedButton(onPressed: getRates, child: const Text('Fetch')),

            const SizedBox(height: 20),

            Expanded(
              child: load
                  ? const Center(child: CircularProgressIndicator())
                  : err != null
                      ? Center(child: Text(err!))
                      : ListView.builder(
                          itemCount: data.length,
                          itemBuilder: (context, i) {
                            var c = data[i];
                            return ListTile(
                              title: Text('${c['CcyNm_RU']} (${c['Ccy']})'),
                              subtitle: Text('Rate: ${c['Rate']} UZS'),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

