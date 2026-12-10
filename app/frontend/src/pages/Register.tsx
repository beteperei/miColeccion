import AuthForm from "../components/AuthForm";

export default function Register() {
  return (
    <AuthForm
      endpoint="register"
      fields={["username", "email", "password"]}
      title="Crear cuenta"
      submitLabel="Registrarme"
      link={{ to: "/login", label: "¿Ya tienes cuenta? Inicia sesión" }}
    />
  );
}
