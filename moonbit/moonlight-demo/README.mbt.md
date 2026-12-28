# neojou/moonlight-demo

Window programs that import `neojou/moonlight`. Run them from `moonbit/`:

```bash
moon -C moonlight-demo run cmd/clear --target native
moon -C moonlight-demo run cmd/triangle --target native
moon -C moonlight-demo run cmd/cube --target native
moon -C moonlight-demo run cmd/hello --target native
moon -C moonlight-demo run cmd/glb --target native
moon -C moonlight-demo run cmd/glb --target native -- path/to/file.glb
```

`cmd/glb` with no path opens `nature/leaf.glb` from the myants model directory.
