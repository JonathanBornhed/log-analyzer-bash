# AGENTS.md

Working rules for anyone (human or AI agent) making changes in this repository.

## Approval and communication

1. **Never modify files without first presenting a plan and receiving my approval.** Describe what you intend to change and wait for a clear "yes" before editing anything. This applies to creating, editing, and deleting files.
2. **Never commit, push, merge, or delete branches without my explicit approval.** Do not run git commands that change history, remotes, or branches unless I specifically ask for them.
3. **Explain every proposed code change in beginner-friendly language.** Say what the change does, why it is needed, and what effect it has, without assuming advanced Bash or security knowledge.
4. **Keep changes small and focused on one GitHub Issue at a time.** Do not bundle unrelated fixes, refactors, or formatting changes into the same set of edits.
5. **Always show a summary of changed files and test results.** List every file you touched and report the outcome of every check you ran (including any warnings or failures).

## Code and security standards

6. **Follow Bash best practices and ShellCheck recommendations.** Quote variable expansions, use `read -r`, handle errors explicitly, and keep scripts clean under `shellcheck`.
7. **Preserve existing functionality unless a change is approved.** Do not alter current behavior, outputs, thresholds, or file locations as an unrequested "improvement"; propose such changes first.
8. **Run `bash -n` and ShellCheck after modifying Bash scripts.** Both checks must pass before you report the work as done. Example commands:
   ```bash
   bash -n log_analyzer.sh
   shellcheck log_analyzer.sh
   ```
9. **Never introduce secrets, tokens, or passwords into the repository.** Do not add credentials to scripts, tests, reports, workflows, or commits, and do not disable the secret-scanning checks.
10. **Follow the existing GitHub Actions security practices.** Keep workflow permissions least-privilege (`contents: read`), pin actions to full commit SHAs, and keep the ShellCheck, Semgrep, and Gitleaks checks in `.github/workflows/security-checks.yml` enabled.
## Project structure

- `log_analyzer.sh` - Main Bash script that analyzes log files.
- `test/` - Test log files used to verify script behavior.
- `reports/` - Directory where analysis reports are saved.
- `images/` - Screenshots used in the README.
- `.github/workflows/` - GitHub Actions security checks.
- `README.md` - Project documentation and usage instructions.
- `VISION.md` - Long-term project goals and future direction.
- `AGENTS.md` - Instructions and rules for AI agents.
