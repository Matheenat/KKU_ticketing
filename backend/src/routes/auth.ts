import { Elysia } from "elysia";

export const authRoutes = new Elysia({ prefix: "/auth"})
  .post("/register", () => "register goes here")
  .post("/login", () => "login goes here")
  .get("/test", () => "hello world")