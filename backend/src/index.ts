import { Elysia } from "elysia";
import { authRoutes } from "./routes/auth";
import { loginRoutes } from "./routes/login";

new Elysia()
  .use(authRoutes)
  .use(loginRoutes)
  .listen(3000)
console.log("Running on http://localhost:3000");