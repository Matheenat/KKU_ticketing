import { Elysia } from "elysia";
import { sql } from "bun";

const app = new Elysia()
  .get("/categories", () => sql`SELECT * FROM category`)
  .listen(3000);

console.log("Running on http://localhost:3000");