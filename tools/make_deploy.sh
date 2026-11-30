#!/bin/bash
# Prints a one-line Studio command-bar script that copies every changed src/ file
# into the open place, pinned to the current commit on GitHub.
# Usage: tools/make_deploy.sh <base-commit>    (files changed between <base-commit> and HEAD)
cd "$(dirname "$0")/.."
SHA=$(git rev-parse HEAD)
FILES=$(git diff --name-only "$1" HEAD -- src | sed "s/.*/'&'/" | paste -sd, -)
echo "local H=game:GetService('HttpService') local SES=game:GetService('ScriptEditorService') local was=H.HttpEnabled H.HttpEnabled=true local sha='$SHA' local n=0 local list={$FILES} for _,p in list do local parts=string.split(p,'/') local obj=game:GetService(parts[2]) for i=3,#parts do local name=parts[i]:gsub('%.lua\$',''):gsub('%.server\$',''):gsub('%.client\$','') if name~='init' then obj=obj and obj:FindFirstChild(name) end end if obj then local ok,src=pcall(H.GetAsync,H,'https://raw.githubusercontent.com/SillyClientt/house-tycoon/'..sha..'/'..p,true) if ok then SES:UpdateSourceAsync(obj,function() return src end) n+=1 else warn('FAIL',p) end else warn('MISSING',p) end end H.HttpEnabled=was print('DEPLOY',n,#list)"
