import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(JokeApp());
}

class JokeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Joke Generator",
      home: JokeScreen(),
    );
  }
}

class JokeScreen extends StatefulWidget {
  @override
  _JokeScreenState createState() => _JokeScreenState();
}

class _JokeScreenState extends State<JokeScreen> {

  String joke = "Press the button to load a joke 😂";
  bool loading = false;
  String error = "";

  // Fetch Joke from API
  Future<void> fetchJoke() async {

    setState(() {
      loading = true;
      error = "";
    });

    try {

      final response = await http.get(
        Uri.parse("https://v2.jokeapi.dev/joke/Any"),
      );

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        setState(() {

          if (data["type"] == "single") {
            joke = data["joke"];
          } else {
            joke = "${data["setup"]}\n\n${data["delivery"]}";
          }

          loading = false;
        });

      } else {
        setState(() {
          error = "Failed to load joke";
          loading = false;
        });
      }

    } catch (e) {

      setState(() {
        error = "No internet connection";
        loading = false;
      });

    }
  }

  @override
  void initState() {
    super.initState();
    fetchJoke();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text("Joke Generator 🤣"),
      ),

      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              loading
                  ? CircularProgressIndicator()
                  : error.isNotEmpty
                  ? Text(
                error,
                style: TextStyle(fontSize: 18, color: Colors.red),
              )
                  : Text(
                joke,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20),
              ),

              SizedBox(height: 30),

              ElevatedButton(
                onPressed: fetchJoke,
                child: Text("Get Another Joke"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
