# SketchUp extension workspace

- Read the root README for installation and desktop setup.
- Implement the user's toolset in `user-extension/` using the SketchUp Ruby API. Use `mcp-extension/` for the optional development connection to SketchUp.
- For live verification, start with `get_model_info` to confirm the active model. If the local connection is unavailable, report that live verification is pending and continue with source review and packaging.
- Build the user's standalone extension with `uv run --locked --project mcp-extension python scripts/build_rbz.py user`. Report the resulting RBZ path and the checks you ran.
