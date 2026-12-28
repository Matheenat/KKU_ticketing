import { Elysia, t} from "elysia";
import { sql } from "bun";

export const loginRoutes = new Elysia({ prefix: "/auth"})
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
    });