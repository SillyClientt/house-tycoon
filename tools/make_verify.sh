#!/bin/bash
# Prints a one-line Studio command-bar script that checks the open place's scripts
# are identical to the repo at HEAD for every src/ file changed since <base-commit>.
# Usage: tools/make_verify.sh <base-commit>     Output in Studio: VERIFY <same> <total> BAD <files>
cd "$(dirname "$0")/.."
SHA=$(git rev-parse HEAD)
FILES=$(git diff --name-only "$1" HEAD -- src | sed "s/.*/'&'/" | paste -sd, -)
echo "local H=game:GetService('HttpService') local was=H.HttpEnabled H.HttpEnabled=true local list={$FILES} local bad={} local n=0 for _,p in list do local parts=string.split(p,'/') local obj=game:GetService(parts[2]) for i=3,#parts do local name=parts[i]:gsub('%.lua\$',''):gsub('%.server\$',''):gsub('%.client\$','') if name~='init' then obj=obj and obj:FindFirstChild(name) end end local ok,src=pcall(H.GetAsync,H,'https://raw.githubusercontent.com/SillyClientt/house-tycoon/$SHA/'..p,true) if obj and ok and obj.Source==src then n+=1 else table.insert(bad,p:match('[^/]+/[^/]+\$')) end end H.HttpEnabled=was print('VERIFY',n,#list,'BAD',table.concat(bad,' '))"
