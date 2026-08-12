# Examples

All commands below were run against a real lab built with
`./scripts/setup-lab.sh /tmp/git-lab-ex`; output is copied verbatim (paths
shortened for readability). Build your own lab and follow along.

## Example 1: a rejected push and how to resolve it

This is the most common thing a new Git user hits when working with a
shared remote, so it's worth reproducing on purpose.

**Setup:** after running `setup-lab.sh`, User1 makes and pushes a change:

```bash
cd lab/LocalRepo_User1
echo "User1 edit" >> Script1.txt
git add Script1.txt
git commit -m "User1: edit Script1.txt line"
git push origin main
```

Meanwhile, User2 — unaware of that push — edits the *same line* and tries to
push too:

```bash
cd lab/LocalRepo_User2
echo "User2 conflicting edit" >> Script1.txt
git add Script1.txt
git commit -m "User2: conflicting edit Script1.txt"
git push origin main
```

```
 ! [rejected]        main -> main (fetch first)
error: failed to push some refs to '.../RemoteRepo.git'
hint: Updates were rejected because the remote contains work that you do not
hint: have locally. This is usually caused by another repository pushing to
hint: the same ref. If you want to integrate the remote changes, use
hint: 'git pull' before pushing again.
```

**Resolve it** by pulling first, as the hint suggests:

```bash
git pull origin main
```

```
Auto-merging Script1.txt
CONFLICT (content): Merge conflict in Script1.txt
Automatic merge failed; fix conflicts and then commit the result.
```

Git couldn't auto-merge because both sides touched the same line. It leaves
conflict markers in the file:

```
This is the script-1 file
<<<<<<< HEAD
User2 conflicting edit
=======
User1 edit
>>>>>>> 6b7e0b3165cdeb8d0a34e9aef17b698dcfff90c2
```

Edit the file to keep whatever combination of content is correct, removing
the `<<<<<<<` / `=======` / `>>>>>>>` markers, then:

```bash
git add Script1.txt
git commit -m "Merge branch 'main' of RemoteRepo into main"
git push origin main
```

The push now succeeds, and `git log --oneline --graph` from either clone
shows all three commits in a single line of history:

```
* 6b7e0b3 User1: edit Script1.txt line
* e3e14cb 2nd commit from LocalRepo_User2: add Script2.txt
* 5c79290 1st commit from LocalRepo_User1: add Script1.txt
```

## Example 2: verifying a bare repo has no working tree

```bash
ls lab/RemoteRepo.git
# HEAD  branches  config  description  hooks  info  objects  refs
```

There's no `Script1.txt` visible here even though it's fully tracked —
because a bare repo has no checkout. Confirm the data is there via Git
itself, not the filesystem:

```bash
git --git-dir=lab/RemoteRepo.git log --oneline
git --git-dir=lab/RemoteRepo.git show HEAD:Script1.txt
```

## Example 3: branching and merging through the shared remote

```bash
cd lab/LocalRepo_User1
git checkout -b feature/add-notes
echo "some notes" > NOTES.md
git add NOTES.md
git commit -m "Add NOTES.md on feature/add-notes"
git push -u origin feature/add-notes

cd ../LocalRepo_User2
git fetch origin
git checkout feature/add-notes
# review, then merge into main:
git checkout main
git merge feature/add-notes
git push origin main
```

This exercises the same fetch/checkout/merge cycle you'd use against a real
GitHub pull request, entirely within the local lab.
