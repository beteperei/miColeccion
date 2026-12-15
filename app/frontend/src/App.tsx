import { Navigate, Route, Routes } from "react-router-dom";
import { GuestOnly, RequireSession } from "./auth/guards";
import Dashboard from "./pages/Dashboard";
import Login from "./pages/Login";
import Register from "./pages/Register";
import Showcase from "./pages/Showcase";

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<Navigate to="/login" replace />} />
      <Route path="/register" element={<GuestOnly><Register /></GuestOnly>} />
      <Route path="/login" element={<GuestOnly><Login /></GuestOnly>} />
      <Route
        path="/dashboard"
        element={<RequireSession><Dashboard /></RequireSession>}
      />
      <Route path="/showcase/:username" element={<Showcase />} />
    </Routes>
  );
}
