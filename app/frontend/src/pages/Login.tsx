import AuthForm from "../components/AuthForm";

export default function Login() {
  return (
    <AuthForm
      endpoint="login"
      fields={["email", "password"]}
      title="Iniciar sesión"
      submitLabel="Entrar"
      link={{ to: "/register", label: "¿No tienes cuenta? Regístrate" }}
    />
  );
}
