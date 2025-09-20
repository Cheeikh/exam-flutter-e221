class RegisterRequest {
  final String nom;
  final String email;
  final String motDePasse;

  const RegisterRequest({
    required this.nom,
    required this.email,
    required this.motDePasse,
  });

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'email': email,
      'motDePasse': motDePasse,
    };
  }
}

class LoginRequest {
  final String email;
  final String motDePasse;

  const LoginRequest({
    required this.email,
    required this.motDePasse,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'motDePasse': motDePasse,
    };
  }
}
