# 23. Backend fundamentals for a frontend developer

For the owner. You do not need to become a backend engineer to ship a full-stack product with AI, but you need enough of the mental model to ask the right questions, notice when the agent is wrong, and read the risky parts of a diff.

Rule for the AI: when a task involves one of these concepts, explain it using this guide's vocabulary, in two or three sentences, tied to the actual code you are writing.

## The big picture

A request's journey:

1. The browser asks DNS where `example.com` lives and gets an address.
2. It opens an encrypted connection (HTTPS, using TLS) to the nearest edge server of the host or CDN.
3. Static files (HTML, CSS, JS, images) come straight from the CDN.
4. Dynamic requests reach your server code: a page render, a server action, a route handler.
5. Your server code checks who is asking, checks what they sent, reads or writes the database, perhaps calls other services, and returns a response.
6. The browser renders the response.

The single most important idea: the browser belongs to the user, not to you. Anything in it can be read, changed or bypassed. Only the server and the database can enforce rules.

## Glossary by topic

### HTTP

| Term | Meaning |
| --- | --- |
| Request and response | The browser sends a method, URL, headers and optional body; the server replies with a status code, headers and body |
| Methods | `GET` read, `POST` create or act, `PUT` and `PATCH` update, `DELETE` remove. `GET` must never change anything |
| Status codes | 2xx success, 3xx redirect, 4xx the caller's problem (400 bad input, 401 not signed in, 403 not allowed, 404 not found, 429 too many requests), 5xx the server's problem |
| Headers | Metadata on a request or response: content type, cookies, caching, security policies |
| Stateless | The server remembers nothing between requests. Whatever identifies you (a cookie) is sent every time |
| CORS | The browser rule that stops one site's JavaScript from reading another site's responses unless that site allows it. It protects users, not your API: tools like curl ignore it |

### Identity

| Term | Meaning |
| --- | --- |
| Authentication | Proving who you are |
| Authorization | Deciding what you may do, per record |
| Session | The server's memory that this browser is signed in as this user |
| Cookie | A small value the browser stores and sends automatically with each request to that site. `HttpOnly` hides it from JavaScript; `Secure` restricts it to HTTPS; `SameSite` limits cross-site sending |
| JWT | A signed token containing claims (user id, expiry). Anyone can read it; nobody can change it without breaking the signature. It proves identity, it does not hide data |
| OAuth | "Sign in with Google": Google confirms identity and sends the user back with proof |
| Hashing | One-way scrambling, used for passwords. You can check a guess but cannot reverse it |
| Encryption | Two-way: with the key, data can be read again |
| MFA | A second proof (code, passkey) in addition to the password |

### Database

| Term | Meaning |
| --- | --- |
| Table, row, column | A spreadsheet with strict rules: the table is the sheet, a row is one record, a column is one field with a type |
| Primary key | The unique id of a row |
| Foreign key | A column pointing at a row in another table, so the database keeps relations valid |
| Constraint | A rule the database enforces on every write: not null, unique, check, foreign key |
| Index | A lookup structure that makes finding rows fast, like a book's index. Costs a little on writes |
| Query | A question or command in SQL |
| Join | Combining rows from related tables in one query |
| Transaction | A group of changes that all succeed or all fail. No half-finished state |
| Migration | A versioned file that changes the database structure. The database's git history |
| ORM | A library that lets you write queries in TypeScript instead of SQL |
| RLS, Row Level Security | Rules inside Postgres that decide, per row, who may read or write it. The database refuses even if your code forgets to check |
| Connection pool | A shared set of open database connections. Serverless functions need one because each opens its own |
| N+1 problem | Loading a list, then running one more query per item. Slow; fetch related data together instead |
| Race condition | Two requests at the same moment both pass a check and both act (two people book the last slot). Prevented by constraints, transactions or locks, never by checking first in code |
| Backup and restore | A copy of the data and the proven ability to bring it back |

Five SQL statements cover most reading you will do:

```sql
select id, title from posts where author_id = 'u1' order by created_at desc limit 20;
insert into posts (title, author_id) values ('Hello', 'u1');
update posts set title = 'Hi' where id = 'p1';
delete from posts where id = 'p1';
select p.title, u.name from posts p join users u on u.id = p.author_id;
```

An `update` or `delete` without `where` hits every row. That is the mistake to look for.

### Server code

| Term | Meaning |
| --- | --- |
| API | A set of URLs or functions that other code calls to read or change data |
| Endpoint, route handler | One URL plus method that runs server code |
| Server action | A server function that your React form or component calls like a function. Still a public endpoint underneath |
| Validation | Checking that input has the expected shape and values before using it |
| Environment variable | Configuration kept outside the code, different per environment. Secrets live here |
| Secret | A value that grants power (API key, database password). Server only |
| Webhook | Another service calling your endpoint to tell you something happened (payment succeeded). Must be verified by signature |
| Idempotent | Safe to run twice: the second run changes nothing more |
| Rate limiting | Capping how often someone can call something |
| Background job, queue | Work done outside the request, later or in the background, with retries |
| Cron | A job that runs on a schedule |
| Cache | A saved copy of a result to avoid redoing work. Fast, and dangerous when one user's data is cached for another |
| Logging | Recording what happened so you can investigate later |
| Middleware or proxy | Code that runs before every matching request (redirects, token refresh). Not where security should live alone |

### Hosting

| Term | Meaning |
| --- | --- |
| Server | A machine running your code continuously |
| Serverless function | Your code runs on demand per request and stops afterwards. No server to manage; time and memory limits apply |
| Cold start | The delay when a serverless function starts after being idle |
| Edge | Small, fast runtimes located close to users, with fewer capabilities than a full server |
| CDN | A worldwide network that serves static files from a location near the visitor |
| SSR, SSG, CSR | HTML made on the server per request; HTML made once at build time; HTML made in the browser by JavaScript |
| Environment | A separate copy of the system: local, preview, staging, production |
| CI/CD | Automation that tests every change and deploys approved ones |
| DNS | The directory that maps a domain name to where the site is hosted |
| TLS certificate | What makes HTTPS work and proves the site is the real one |
| Region | The physical location of your server or database. Keep them close together |

### Security words

| Term | Meaning |
| --- | --- |
| XSS | An attacker gets their script to run in your page, in other users' browsers |
| SQL injection | Input is treated as part of a query and changes what it does |
| CSRF | Another site makes a signed-in user's browser send a request to yours |
| IDOR | Changing an id in a URL or request returns someone else's data because ownership was not checked |
| SSRF | Tricking your server into fetching an internal or attacker-chosen URL |
| Least privilege | Every key, role and person gets only the access they need |
| Defence in depth | Several independent layers, so one mistake is not fatal |

## How to read a backend diff

You do not need to follow every line. Ask these questions of each server function:

1. Who can call this? Where does it check that the caller is signed in?
2. Where does the user id come from? (It must come from the session.)
3. Where is the input validated?
4. Where does it check that this user may touch this specific record?
5. What happens when it fails halfway?
6. What does it return? Is there anything the user should not see?
7. What happens if it is called twice, or a thousand times?
8. Is there a test for the signed-out and wrong-user cases?

For a migration: does it add or destroy? Is RLS enabled on new tables? Can it be reversed?

If you cannot answer one, ask the agent that exact question. A good answer points to a line of code.

## Questions that make the agent teach you

- "Explain this function as if I only know frontend. What would break if I removed each step?"
- "What are the three most likely ways this could be attacked or misused?"
- "Show me the request this page sends and the SQL that runs because of it."
- "What is the simplest version of this that is still correct and secure?"
- "What did you assume that I did not tell you?"
- "Which part of this would a senior backend engineer criticise?"

## A learning path alongside real projects

Learn each idea when a project needs it; that is when it sticks.

1. HTTP and the request journey: watch the Network tab of your own app.
2. SQL basics and schema design: write the migrations for one project by hand with the agent explaining.
3. Auth and RLS: write the permission tests yourself.
4. Server actions and validation: build one feature end to end without the agent, then compare with its version.
5. Deployment, environments and DNS: do one launch entirely yourself.
6. Webhooks and payments in test mode.
7. Background jobs, caching, monitoring.
8. Performance and scaling, when a real problem appears.

Reference material:

- [developer-roadmap](https://github.com/nilbuild/developer-roadmap): the backend and full-stack roadmaps show what exists and in what order.
- [nodebestpractices](https://github.com/goldbergyoni/nodebestpractices): how production Node.js code is structured.
- [system-design-primer](https://github.com/donnemartin/system-design-primer): how larger systems fit together, for later.
- [MDN Web Docs](https://github.com/mdn/content): the reference for HTTP, cookies, CORS and browser APIs.
- [OWASP Cheat Sheet Series](https://github.com/OWASP/CheatSheetSeries): short, practical security guidance per topic.
- [project-guidelines](https://github.com/elsewhencode/project-guidelines): general JavaScript project practices.
