import type { ReactNode } from "react";
import { Navigate } from "react-router-dom";
import { hasSession } from "./session";

export function GuestOnly({ children }: { children: ReactNode }) {
  return hasSession() ? <Navigate to="/dashboard" replace /> : children;
}

export function RequireSession({ children }: { children: ReactNode }) {
  return hasSession() ? children : <Navigate to="/login" replace />;
}
