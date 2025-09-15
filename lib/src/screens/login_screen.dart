import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lista_coop/src/services/auth_service.dart';
import 'package:lista_coop/src/screens/lists_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _auth = AuthService();

  String _errorMessage = '';

  Future<void> _signIn() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _errorMessage = '';
      });
      try {
        await _auth.signInWithEmail(
            _emailController.text.trim(), _passwordController.text.trim());
        // avancar somente se o login for bem-sucedido
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ListsScreen()),
        );
      } on FirebaseAuthException catch (e) {
        setState(() {
          if (e.code == 'user-not-found') {
            _errorMessage = 'Nenhum usuário encontrado para este e-mail.';
          } else if (e.code == 'wrong-password') {
            _errorMessage = 'Senha incorreta. Por favor, tente novamente.';
          } else {
            _errorMessage = 'Ocorreu um erro. Por favor, tente novamente.';
          }
        });
      }
    }
  }

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _errorMessage = '';
      });
      try {
        await _auth.registerWithEmail(
            _emailController.text.trim(), _passwordController.text.trim());
        // avancar somente se o registro for bem-sucedido
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ListsScreen()),
        );
      } on FirebaseAuthException catch (e) {
        setState(() {
          if (e.code == 'email-already-in-use') {
            _errorMessage = 'Este e-mail já está em uso.';
          } else if (e.code == 'weak-password') {
            _errorMessage = 'A senha é muito fraca.';
          } else {
            _errorMessage = 'Ocorreu um erro. Por favor, tente novamente.';
          }
        });
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _errorMessage = '';
    });
    dynamic result = await _auth.signInWithGoogle();
    if (result == null) {
      setState(() {
        _errorMessage = 'Falha no login com Google.';
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ListsScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lista Coop'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'E-mail'),
                validator: (val) => val!.isEmpty ? 'Insira um e-mail' : null,
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: 'Senha'),
                obscureText: true,
                validator: (val) =>
                    val!.length < 6 ? 'A senha deve ter 6+ caracteres' : null,
              ),
              SizedBox(height: 20),
              if (_errorMessage.isNotEmpty)
                Text(
                  _errorMessage,
                  style: TextStyle(color: Colors.red),
                ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: _signIn,
                child: Text('Login'),
              ),
              TextButton(
                onPressed: _register,
                child: Text('Registrar'),
              ),
              SizedBox(height: 20),
              Divider(thickness: 1),
              Text('Ou'),
              SizedBox(height: 10),
              ElevatedButton.icon(
                icon: Icon(Icons.login),
                label: Text('Login com Google'),
                onPressed: _signInWithGoogle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
