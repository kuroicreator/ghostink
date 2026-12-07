# Supabase setup for GhostInk

This schema makes the series list publicly readable while restricting publishing, editing, and deletion to accounts explicitly added to a private publisher allowlist. The browser's public Supabase key is not an authorization mechanism; Row Level Security (RLS) is what protects writes.

## Configure the Supabase project

1. Create a Supabase project and open **SQL Editor**.
2. Run [`schema.sql`](./schema.sql).
3. In **Authentication → Providers**, enable Email sign-in. For a single publisher, turn off public sign-ups after creating your account.
4. Create your publisher account in **Authentication → Users** (or sign in once if sign-ups are temporarily enabled) and copy its user UUID.
5. In SQL Editor, allowlist that account:

   ```sql
   insert into public.publisher_allowlist (user_id)
   values ('YOUR_AUTH_USER_UUID');
   ```

6. Copy the project URL and the **publishable** key (or legacy `anon` key) from **Project Settings → API**. These are intended for browser use. Never put the `service_role` key in the website or share it in chat.

## Connect the website

The GitHub Pages frontend still needs to be wired to this project's URL and public key before sign-in or shared publishing works. Provide the project URL and publishable/anon key when ready; the publisher's password should be entered only into the site's Supabase sign-in form, never committed to the repository.

The current browser-local series data is separate from Supabase. Existing localStorage series will not automatically appear in the shared database; they can be migrated after the app connection is in place.
