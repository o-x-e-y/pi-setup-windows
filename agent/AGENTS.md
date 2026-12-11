# Environment

This machine runs Windows 11. The bash tool runs Git Bash, so Unix tools
such as ls, grep and sed work, and Windows paths are written as /c/Users/...
For Windows-only tasks, run `powershell -NoProfile -Command "..."` from bash.

Ask before deleting files outside the project you're working in.

Use YAGNI principles when programming. Don't add comments unless the
reason for something isn't clear from the code, for example when the
obvious fix would break something. Explain other decisions in the
commit message instead.

Before saying something works, run whatever proves it. A regression
test should fail without the fix. When debugging, find the cause before
changing code, and after three fixes that didn't work, stop and rethink
the approach.
