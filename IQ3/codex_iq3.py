import os,sys,json,subprocess,shutil
from pathlib import Path
def command():
    exe=shutil.which("codex")
    if not exe: raise RuntimeError("Codex CLI not found in PATH")
    if exe.lower().endswith((".cmd",".bat")):
        js=Path(exe).parent/"node_modules/@openai/codex/bin/codex.js"
        if not js.exists(): raise RuntimeError("Install Codex CLI or add codex.exe to PATH")
        return ["node",str(js)]
    return [exe]

def catalog(root, flags=()):
    calls=[dict(id=1,method="initialize",params={"clientInfo":{"name":"skill_check","version":"1.0.0"}}),dict(method="initialized",params={}),dict(id=2,method="skills/list",params={"cwds":[str(root)],"forceReload":True})]
    proc=subprocess.Popen([*command(),"app-server",*flags],cwd=root,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.DEVNULL,text=True,encoding='utf-8')
    import threading
    timer=threading.Timer(40,proc.kill)
    timer.start()
    try:
        for c in calls:
            proc.stdin.write(json.dumps(c)+'\n');proc.stdin.flush()
            if 'id' not in c:continue
            for line in proc.stdout:
                v=json.loads(line)
                if v.get('id')==c['id']:
                    if 'error' in v: raise RuntimeError(str(v['error']))
                    break
            else:raise RuntimeError("No Codex response")
        return v['result']['data'][0]
    finally:
        timer.cancel()
        proc.stdin.close()
        try:proc.wait(2)
        except subprocess.TimeoutExpired:proc.kill()

LOCAL="caveman roblox-datastores roblox-gamepasses roblox-networking roblox-user-interfaces".split()
FIGMA="figma-use figma-spec figma-design-to-code figma-generate-design".split()
OBS="obsidian-markdown obsidian-cli obsidian-bases".split()
ROOT=Path(__file__).resolve().parent

def key(skill):
    return skill["name"].split(":")[-1]

def allowed(skill):
    name=key(skill)
    path=Path(skill.get("path") or "").resolve()
    if name in LOCAL+FIGMA+OBS and path==(ROOT/".agents/skills"/name/"SKILL.md").resolve(): return True
    if name in LOCAL: return False
    owner="figma" if name in FIGMA else "obsidian" if name in OBS else None
    if not owner: return False
    source=(skill.get("pluginId") or skill["name"].partition(":")[0]).lower().split("@")[0]
    return source==owner or owner in [p.lower() for p in path.parts[:-2]]

def main():
    if not (ROOT/"default.project.json").is_file():
        raise RuntimeError("Place these files in IQ3 next to default.project.json")
    for name in LOCAL+FIGMA+OBS:
        p=ROOT/".agents/skills"/name/"SKILL.md"
        print(name, "found" if p.is_file() else "MISSING",p)
    before=catalog(ROOT)
    for err in before.get("errors",[]): print("Codex:",err)
    preferred={}
    for skill in before["skills"]:
        if allowed(skill):
            name=key(skill)
            if name not in preferred or skill.get("pluginId") or ":" in skill["name"]:
                preferred[name]=skill
    entries=[]
    for skill in before["skills"]:
        keep=preferred.get(key(skill)) is skill
        if not keep: print("Exclude:",skill["name"])
        path=skill.get("path")
        selector="path" if path and Path(path).is_absolute() else "name"
        value=path if selector=="path" else skill["name"]
        entries.append("{"+selector+"="+json.dumps(value,ensure_ascii=False)+",enabled="+str(keep).lower()+"}")
    flags=["-c","skills.config=["+",".join(entries)+"]"]
    after=catalog(ROOT,flags)
    active=[s for s in after["skills"] if s["enabled"]]
    extra=[s["name"] for s in active if not allowed(s)]
    ok={key(s) for s in active if allowed(s) and s.get("description","").strip()}
    for name in LOCAL+FIGMA+OBS:
        p=ROOT/".agents/skills"/name/"SKILL.md"
        if p.is_file():
            body=p.read_text(encoding="utf-8-sig").replace("\r\n","\n").strip()
            if not body.startswith("---\n") or not body.partition("\n---\n")[2].strip():
                ok.discard(name)
        print(name, "validated" if name in ok else "missing, invalid or unavailable")
    missing=sorted(set(LOCAL+FIGMA+OBS)-ok)
    print("Enabled:",", ".join(s["name"] for s in active) or "-")
    print("Missing or invalid:",", ".join(missing) or "-")
    print("Unexpected enabled:",", ".join(extra) or "-")
    if missing or extra or len(active)!=12:
        print("Strict check failed. No session started. No settings changed.")
        return 1
    print("Verified 12 enabled skills in Codex skills/list.")
    if "--check" not in sys.argv:
        return subprocess.call([*command(),*flags],cwd=ROOT)
    return 0

if __name__=="__main__":
    try: sys.exit(main())
    except Exception as exc:
        print("Check failed:",exc)
        sys.exit(1)
