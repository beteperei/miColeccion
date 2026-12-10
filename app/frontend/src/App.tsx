import { Route, Routes } from "react-router-dom";
import { GuestOnly, RequireSession } from "./auth/guards";
import Dashboard from "./pages/Dashboard";
import Home from "./pages/Home";
import Login from "./pages/Login";
import Register from "./pages/Register";

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<Home />} />
      <Route path="/register" element={<GuestOnly><Register /></GuestOnly>} />
      <Route path="/login" element={<GuestOnly><Login /></GuestOnly>} />
      <Route
        path="/dashboard"
        element={<RequireSession><Dashboard /></RequireSession>}
      />
    </Routes>
  );
}
