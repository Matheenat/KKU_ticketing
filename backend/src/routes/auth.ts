import { Elysia ,status,t } from "elysia";
import { sql } from "bun";

export const authRoutes = new Elysia({ prefix: "/auth"})
    .post("/login", async ({ body, status }) => {
        const email = body.email.trim().toLowerCase();
        const [user] = await sql`
          SELECT user_id, password_hash FROM users WHERE email = ${email}`;
        const ok = user && await Bun.password.verify(body.password, user.password_hash);
        if (!ok) return status(401, "Wrong email or password") 
        return ("Password is correct");
    },{
        body: t.Object({
            email: t.String(),
            password: t.String(),
        }),
    })

    .post("/register", async ({body, status}) => {
      const email = body.email.trim().toLowerCase();
      const [email_exist] = await sql`
        SELECT 1 FROM users WHERE email = ${email} OR student_id = ${body.studentId}`;
      if(email_exist) return status(409, "Account already exist")
      const hash = await Bun.password.hash(body.password);
      await sql`
        INSERT INTO users (email, first_name, last_name, student_id, password_hash)
        VALUES (${email}, ${body.firstName}, ${body.lastName}, ${body.studentId}, ${hash})`;
      return status(201, "Account created")
    }, {
      body: t.Object({
        email: t.String({ format: "email", maxLength: 255 }),
        password: t.String({ minLength: 8, maxLength: 128 }),
        firstName: t.String({ minLength: 1, maxLength: 63 }),
        lastName: t.String({ minLength: 1, maxLength: 63 }),
        studentId: t.String({ minLength: 1, maxLength: 11 }),
      }),
    });