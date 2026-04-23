import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  late double _height, _width;
  String _email = '', _password = '', _rollno = '', _name = '';
  final GlobalKey<FormState> _key = GlobalKey<FormState>();
  bool _showPassword = false, _load = false, _isLogin = true;
  String _selectedRole = 'student';

  @override
  Widget build(BuildContext context) {

    _height = MediaQuery.of(context).size.height;
    _width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: Text('Attendance'),
      ),
      body: Container(
        height: _height,
        width: _width,
        padding: EdgeInsets.only(bottom: 5),
        child: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              image(),
              welcomeText(),
              loginText(),
              form(),
              if (_isLogin) forgetPassText(),
              SizedBox(height: _height / 20),
              button(),
              SizedBox(height: _height / 40),
              toggleLoginSignup(),
              SizedBox(height: _height / 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget image(){
    return Container(
      margin: EdgeInsets.only(top: _height / 30.0),
        height: 100.0,
        width: 100.0,
        decoration: new BoxDecoration(
          shape: BoxShape.circle,
        ),
        child: new Image.asset('assets/images/login.png'),
    );
  }

  Widget welcomeText(){
    return Container(
      margin: EdgeInsets.only(left: _width / 20, top: _height / 100),
      child: Row(
        children: <Widget>[
          Text(
            "Welcome",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 50,
            ),
          ),
        ],
      ),
    );
  }

  Widget loginText() {
    return Container(
      margin: EdgeInsets.only(left: _width / 15.0),
      child: Row(
        children: <Widget>[
          Text(
            _isLogin ? "Sign in to your account" : "Create a new account",
            style: TextStyle(
              fontWeight: FontWeight.w200,
              fontSize: 17,
            ),
          ),
        ],
      ),
    );
  }

  Widget form() {
    return Container(
      margin: EdgeInsets.only(
          left: _width / 12.0,
          right: _width / 12.0,
          top: _height / 25.0),
      child: Form(
        key: _key,
        child: Column(
          children: <Widget>[
            roleDropdown(),
            SizedBox(height: _height / 40.0),
            emailBox(),
            SizedBox(height: _height / 40.0),
            if (!_isLogin && _selectedRole == 'student') ...[
              nameBox(),
              SizedBox(height: _height / 40.0),
              rollNoBox(),
              SizedBox(height: _height / 40.0),
            ],
            passwordBox(),
          ],
        ),
      ),
    );
  }

  Widget roleDropdown() {
    return Material(
      borderRadius: BorderRadius.circular(30.0),
      elevation: 10,
      child: DropdownButtonFormField<String>(
        initialValue: _selectedRole,
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.person, color: Colors.redAccent, size: 20),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide.none),
        ),
        items: [
          DropdownMenuItem(value: 'student', child: Text('Student')),
          DropdownMenuItem(value: 'staff', child: Text('Teacher')),
          DropdownMenuItem(value: 'admin', child: Text('Admin')),
        ],
        onChanged: (val) {
          setState(() {
            _selectedRole = val ?? 'student';
          });
        },
      )
    );
  }

  Widget emailBox(){
   return Material(
      borderRadius: BorderRadius.circular(30.0),
      elevation: 10,
      child:TextFormField(
        onSaved: (input) => _email = input ?? '',
        keyboardType: TextInputType.emailAddress,
        cursorColor: Colors.redAccent,
        obscureText: false,
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.email, color: Colors.redAccent, size: 20),
          hintText: "Email ID",
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget nameBox(){
    return Material(
      borderRadius: BorderRadius.circular(30.0),
      elevation: 10,
      child:TextFormField(
        onSaved: (input) => _name = input ?? '',
        keyboardType: TextInputType.name,
        cursorColor: Colors.redAccent,
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.person_outline, color: Colors.redAccent, size: 20),
          hintText: "Full Name",
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget rollNoBox(){
    return Material(
      borderRadius: BorderRadius.circular(30.0),
      elevation: 10,
      child:TextFormField(
        onSaved: (input) => _rollno = input ?? '',
        keyboardType: TextInputType.text,
        cursorColor: Colors.redAccent,
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.badge, color: Colors.redAccent, size: 20),
          hintText: "Roll Number (e.g. 101)",
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget passwordBox(){
   return Material(
      borderRadius: BorderRadius.circular(30.0),
      elevation: 10,
      child:TextFormField(
        onSaved: (input) => _password = input ?? '',
        keyboardType: TextInputType.visiblePassword,
        cursorColor: Colors.redAccent,
        obscureText: !_showPassword,
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.lock, color: Colors.redAccent, size: 20),
          suffixIcon: IconButton(
            icon: Icon(
              _showPassword ? Icons.visibility : Icons.visibility_off,
              color: this._showPassword ? Colors.redAccent : Colors.grey,
            ),
            onPressed: () {
              setState(() => this._showPassword = !this._showPassword);
            },
          ),
          hintText: "Password",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30.0),
            borderSide: BorderSide.none
          ),
        ),
      ),
    );
  }

  Widget forgetPassText() {
    return Container(
      margin: EdgeInsets.only(top: _height / 40.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            "Forgot your password?",
            style: TextStyle(fontWeight: FontWeight.w400,fontSize: 13),
          ),
          SizedBox(
            width: 5,
          ),
          GestureDetector(
            onTap: () {
              Navigator.of(context).pushNamed('forgotpassword');
            },
            child: Text(
              "Recover",
              style: TextStyle(
                  fontWeight: FontWeight.w600, color: Colors.redAccent),
            ),
          )
        ],
      ),
    );
  }
  
  Widget toggleLoginSignup() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isLogin = !_isLogin;
        });
      },
      child: Text(
        _isLogin ? "Don't have an account? Register Here" : "Already have an account? Log In",
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent, fontSize: 15),
      ),
    );
  }

  Widget button() {
    return !_load ? ElevatedButton(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
        padding: EdgeInsets.all(0.0),
      ),
      onPressed: (){
        RegExp regExp = new RegExp(r'^([a-zA-Z0-9_\-\.]+)@([a-zA-Z0-9_\-\.]+)\.([a-zA-Z]{2,5})$');
        final formstate = _key.currentState;
        formstate?.save();
        if(_email.isEmpty){
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Email Cannot be empty')));
        }else if(_password.length < 6){
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Password needs to be atleast six characters')));
        }else if(!regExp.hasMatch(_email)){
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Enter a Valid Email')));
        }else{
          setState((){_load = true;});
          if (_isLogin) {
            signIn();
          } else {
            signUp();
          }
        }
      },
      child: Container(
        alignment: Alignment.center,
        width: _width/2,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(20.0)),
          gradient: LinearGradient(
            colors: <Color>[Colors.orange[200]!, Colors.pinkAccent],
          ),
        ),
        padding: const EdgeInsets.all(12.0),
        child: Text(_isLogin ? 'SIGN IN' : 'REGISTER',style: TextStyle(fontSize: 15, color: Colors.white)),
      ),
    ): Center(
      child: CircularProgressIndicator(),
    );
  }

  Future<void> signIn() async {    
    try{
      UserCredential result =  await FirebaseAuth.instance.signInWithEmailAndPassword(email: _email, password: _password);
      User? user = result.user;
      
      DocumentSnapshot snapshot = await FirebaseFirestore.instance.collection('users').doc(user!.uid).get();
      var data = snapshot.data() as Map<String, dynamic>?;
      
      if (data != null && data['role'] != _selectedRole) {
        await FirebaseAuth.instance.signOut();
        setState((){_load = false;});
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: You selected $_selectedRole but are registered as ${data['role']}!')));
        return;
      }

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('email', user.email!);
      prefs.setString('role', data?['role'] ?? _selectedRole);
      prefs.setString('userid', data?['rollno'] ?? user.uid);
      setState((){_load = false;});
      Navigator.of(context).pushReplacementNamed('home');
    } on FirebaseAuthException catch(e){
      setState((){_load = false;});
      print(e.message);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'Error')));
    } catch(e) {
      setState((){_load = false;});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> signUp() async {    
    try{
      UserCredential result =  await FirebaseAuth.instance.createUserWithEmailAndPassword(email: _email, password: _password);
      User? user = result.user;
      
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).set({
        'role': _selectedRole,
        'email': _email,
        if (_selectedRole == 'student') 'rollno': _rollno,
        if (_selectedRole == 'student') 'name': _name,
      });

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('email', user.email!);
      prefs.setString('role', _selectedRole);
      prefs.setString('userid', _selectedRole == 'student' ? _rollno : user.uid);
      
      setState((){_load = false;});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration Successful!')));
      Navigator.of(context).pushReplacementNamed('home');
    } on FirebaseAuthException catch(e){
      setState((){_load = false;});
      print(e.message);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'Error')));
    } catch(e) {
      setState((){_load = false;});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}
