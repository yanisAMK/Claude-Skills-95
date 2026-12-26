# Domain 4: Injection and untrusted input

**Applies** always. Untrusted input is anything the application did not create itself in this request: request data, headers, files, data read back from the database that a user once supplied, responses from third parties, webhook bodies, and model output.

## Map first

- **Sinks.** Find every place where data becomes code or structure: database queries (SQL and non-SQL), shell and process execution, template rendering, HTML output, file paths, dynamic evaluation, deserializers, XML parsers, regular expressions built from input, log lines, mail headers, HTTP headers and redirects, spreadsheet and PDF generation, LDAP and directory queries.
- **Parsers.** Every component that parses a format from outside: JSON with size and depth, XML, YAML, CSV and spreadsheets, archives, images, PDFs, office documents, markdown, email.
- **Validation layer.** Where input is validated (a schema at the boundary, per handler, nowhere) and which entry points bypass it.
- **File handling.** Upload endpoints, import features, where files are stored, how they are named, how they are served, what processes them afterwards.

Work from sinks back to sources: for each sink, ask where its arguments come from. This finds second-order injection (stored once, used unsafely later) that reading handlers top-down misses.

## Checks

**Queries**

- INJ-1 SQL is built with parameters or a safe ORM API everywhere. Search for string concatenation, interpolation and format calls near query execution, raw-query escape hatches of the ORM, and dynamic `ORDER BY`, column, table and `LIMIT` fragments, which cannot be parameterized and must come from an allowlist.
- INJ-2 NoSQL and document stores: user input cannot supply operators or change the query's shape. A JSON body that turns a string into an object (`{"$ne": null}`, `{"$gt": ""}`), a query-language string assembled from input, server-side JavaScript or function evaluation in the store, and filter objects passed straight from the request are the patterns. Enforce types at the boundary: a field expected to be a string must be rejected when it is an object or array.
- INJ-3 Search and filter features that accept a query language, sort key or field list from the client restrict them to an allowlist.
- INJ-4 Other interpreters: LDAP filters, XPath, GraphQL built by concatenation, search-engine query DSLs, expression languages.

**Code and command execution**

- INJ-5 No shell with interpolated input. Process execution uses an argument array, never a shell string; user input is never an option name (guard against values that start with `-`); the executable path is fixed.
- INJ-6 No dynamic evaluation of input: `eval`, dynamic `Function`, `exec`, dynamic imports or requires from input, reflection that picks a class or method from a request value.
- INJ-7 Server-side templates never compile a template from user input; user data is passed only as variables. Check email, document and report templating and any "custom template" feature.
- INJ-8 Deserialization: native object deserializers (language-specific binary or object formats, YAML loaders that construct arbitrary types, polymorphic JSON type handling) are never fed untrusted data. Use plain data formats with a schema.
- INJ-9 Prototype pollution and similar merge flaws: recursive merge, deep-set and "path" helpers reject `__proto__`, `constructor` and `prototype` keys; objects built from input use null prototypes or maps where keys are user-controlled.

**Output and the browser**

- INJ-10 Cross-site scripting (XSS): HTML output is encoded for its context (HTML body, attribute, JavaScript, URL, CSS) by the framework's auto-escaping. Find every bypass: raw-HTML helpers and "trust this" APIs, direct DOM writes (`innerHTML`, `document.write`), templates with escaping turned off, markdown or rich text rendered without a maintained sanitizer, user-controlled `href`/`src` (block `javascript:` and `data:` schemes), SVG uploads served inline.
- INJ-11 User-supplied HTML that must be kept is sanitized with a maintained allowlist sanitizer on output (or on input and output), not with regular expressions.
- INJ-12 JSON embedded in pages is escaped for the script context. Responses carry correct content types and `X-Content-Type-Options: nosniff`.
- INJ-13 Generated documents: spreadsheet exports neutralize cells that begin with `=`, `+`, `-`, `@`, tab or carriage return (formula injection); HTML-to-PDF renderers do not load remote or local resources from user content (which becomes request forgery or file read).
- INJ-14 Headers and logs: input placed in response headers, mail headers or log lines has line breaks removed (header injection, log forging).

**Paths and files**

- INJ-15 File paths are never built from input directly. Resolve the final path and check that it stays inside the intended directory; reject `..`, absolute paths, null bytes and encoded variants. Prefer server-generated names and an id-to-path lookup.
- INJ-16 Uploads are validated on the server: size limit enforced while streaming, an allowlist of types checked by content (magic bytes) and not only by extension or the client's content type, a count limit per request and per user.
- INJ-17 Uploaded files are stored outside the web root or in object storage, under generated names, without execute permission, and served with `Content-Disposition: attachment` or from a separate cookieless origin, with the stored type, never a sniffed one. Authorization on download is in domain 3.
- INJ-18 Archives are extracted safely: entry paths are checked (zip slip), symlinks rejected, and total uncompressed size, entry count and nesting are capped (archive bombs).
- INJ-19 Complex formats (images, PDFs, office files, media) are processed by maintained libraries, with resource limits, ideally in a separate process or sandbox with no network and a timeout. Image dimensions are capped before decoding. Uploaded files are scanned for malware where the product shares them between users.
- INJ-20 XML parsers have external entities and DTD processing disabled (XXE). This includes formats that are XML inside: office documents, SVG, SAML, some feeds.
- INJ-21 Imports (CSV, spreadsheets, third-party tool output) treat every cell and field as untrusted input to all of the checks above, and enforce row, column and cell-size limits.

**Validation and resource limits**

- INJ-22 Every entry point validates input against a schema on the server: types, lengths, ranges, formats, enumerations, unknown fields rejected or dropped. Client-side validation counts for nothing.
- INJ-23 Request bodies have a size limit, JSON has a depth limit, arrays and pagination have maximum sizes, and string fields have maximum lengths.
- INJ-24 Regular expressions applied to input are safe from catastrophic backtracking (ReDoS), or run with a timeout or a linear-time engine. Regular expressions are never built from raw input.
- INJ-25 Unicode and encoding: input is normalized once, before validation; comparisons for identity (usernames, emails, domains) use a canonical form.

## Negative tests

Local or disposable environments only, after the pre-flight in the ground rules. Without one, record the test as not run.

- For each query sink reachable from input: a quote and a boolean payload for SQL; an operator object and a type change for document stores; observe a changed result set or an error that shows the structure.
- A template expression (`{{7*7}}`, `${7*7}`) in every field that ends up in a rendered template or email.
- Script and event-handler payloads in every field shown to another user, including file names, and in markdown and rich-text fields; check the rendered DOM, not the API response.
- `../` sequences, absolute paths and encoded variants in every file name and path parameter.
- Upload: a script with an image extension, an oversized file, an archive with a `../` entry, a small archive that expands enormously, an SVG with a script, an XML file with an external entity.
- A formula in a field that is later exported to a spreadsheet.
- A 10 MB JSON body, a deeply nested one, a pathological string for each input regular expression.

## Fix patterns

- A validation schema per entry point at the boundary, shared between documentation and enforcement where the framework allows.
- Parameterized queries only; a lint rule or review check that flags raw query construction.
- Central output encoding; remove raw-HTML bypasses or wrap them with a sanitizer.
- A single file service that owns naming, storage, type checking and serving.
- Parse hostile formats in an isolated worker with limits.

## Leave to a human

Choosing a malware scanning service, and deciding which file types the product really needs to accept.
