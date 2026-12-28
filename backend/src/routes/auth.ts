import { Elysia, t } from "elysia";
import { sql } from "bun";

const registerBody = t.Object({
  email: t.String({ format: "email", maxLength: 255 }),
  password: t.String({ minLength: 8, maxLength: 128 }),
  firstName: t.String({ minLength: 1, maxLength: 63 }),
  lastName: t.String({ minLength: 1, maxLength: 63 }),
  studentId: t.String({ minLength: 1, maxLength: 11 }),
});

export const authRoutes = new Elysia({ prefix: "/auth" })
  .post("/register", async ({ body, status }) => {
    const email = body.email.trim().toLowerCase();
    const hash = await Bun.password.hash(body.password);

    try {
      const [user] = await sql`
        INSERT INTO users (email, first_name, last_name, student_id, password_hash)
        VALUES (${email}, ${body.firstName}, ${body.lastName}, ${body.studentId}, ${hash})
        RETURNING user_id, email`;
      return status(201, user);
    } catch (err: any) {
      if (err.errno === "23505") return status(409, "Account already exists");
      throw err;
    }
  }, { body: registerBody });