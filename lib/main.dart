import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Map<String, dynamic>? _userData;
  AccessToken? _accessToken;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  _checkLoginStatus() async {
    final accessToken = await FacebookAuth.instance.accessToken;
    setState(() {
      _checking = false;
    });

    if (accessToken != null) {
      print(accessToken.toJson());
      final userData = await FacebookAuth.instance.getUserData();

      _accessToken = accessToken;
      setState(() {
        _userData = userData;
      });
    } else {
      _login();
    }
  }

  _login() async {
    final result = await FacebookAuth.instance.login(
      loginBehavior: LoginBehavior.webOnly, // Force web view
      permissions: ['email', 'public_profile'],
    );

    if (result.status == LoginStatus.success) {
      _accessToken = result.accessToken;

      final userData = await FacebookAuth.instance.getUserData();
      _userData = userData;
    } else {
      print(result.status);
      print(result.message);
    }

    setState(() {
        _checking = false;
      });
  }

  void loginWithFacebook() async {
  // Force web dialog instead of native app
  final LoginResult result = await FacebookAuth.instance.login(
    loginBehavior: LoginBehavior.webOnly, // Force web view
    permissions: ['email', 'public_profile'],
  );
  
  if (result.status == LoginStatus.success) {
    // Login successful
    final AccessToken accessToken = result.accessToken!;
    print('Access token: ${accessToken.tokenString}');
  } else {
    // Login failed
    print('Login failed: ${result.status}');
    print('Message: ${result.message}');
  }
}

Future<void> loginWithFacebookNew() async {
  // Set the loginBehavior to .webOnly to force a web view
  final LoginResult result = await FacebookAuth.instance.login(
    loginBehavior: LoginBehavior.webOnly, // <-- This is the key line
    permissions: ['email', 'public_profile'],
  );

  // Handle the result
  switch (result.status) {
    case LoginStatus.success:
      // User logged in successfully
      final AccessToken accessToken1 = result.accessToken!;
      print('Success! Access Token: ${accessToken1.tokenString}');
      
      // Get user data
      final userData = await FacebookAuth.instance.getUserData();
      print('User Data: $userData');
      
      // Navigate to your home screen or process the data
      break;
      
    case LoginStatus.cancelled:
      // User cancelled the login process
      print('Login cancelled by the user.');
      break;
      
    case LoginStatus.failed:
      // Login failed
      print('Login failed. Error: ${result.message}');
      break;
      
    default:
      print('Unknown login status.');
      break;
  }
}


  _logout() async {
    await FacebookAuth.instance.logOut();
    setState(() {
      _accessToken = null;
      _userData = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('Facebook Login'),
        ),
        body: Container(
          child: _checking
              ? Center(child: CircularProgressIndicator())
              : _userData != null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Welcome, ${_userData!['name']}!'),
                        ElevatedButton(
                          onPressed: _logout,
                          child: Text('Logout'),
                        ),
                      ],
                    )
                  : ElevatedButton(
                      onPressed: _login,
                      child: Text('Login with Facebook'),
                    ),
        ),
      ),
    );
  }
}