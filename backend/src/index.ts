import { Elysia } from "elysia";
import { authRoutes } from "./routes/auth";

new Elysia()
  .use(authRoutes)
  .listen(3000)
console.log("Running on http://localhost:3000");