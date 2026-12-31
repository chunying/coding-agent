# coding-agent

An isolated Docker runtime for coding agents: Claude Code, Codex, and OpenCode.

The container runs as a user with your own username, UID, GID, and home path,
but it only sees the `working/` directory of this repository, not your real home
directory.

## What's inside

The image is based on `debian:trixie-slim` and includes:

- **Coding agents**: [Claude Code](https://www.npmjs.com/package/@anthropic-ai/claude-code) (`claude`),
  [Codex](https://www.npmjs.com/package/@openai/codex) (`codex`), and
  [OpenCode](https://www.npmjs.com/package/@opencode/cli) (`opencode`)
- **Languages and build tools**: Node.js LTS (via `fnm`), Python 3, `uv`,
  `build-essential`, `cmake`
- **TeX**: `texlive-full`
- **Utilities**: `git`, `zsh`, `tmux`, `vim`, `htop`, `curl`, `wget`, and others

`texlive-full` makes the image large and the first build slow. If you don't need
LaTeX, remove it from `docker/Dockerfile` before building.

## Requirements

Docker, with the Compose plugin if you want to use the `docker compose` commands.

## Quick start

Run these commands from the repository root.

1. **Setup**: generate `.env` with your username, UID, GID, and home path.
   Docker Compose needs this file, so do this before any `docker compose`
   command.

   ```sh
   sh ./gen-dot-env.sh
   ```

2. **Build** the `chuang/coding-agent` image.

   ```sh
   docker compose build
   # or
   sh ./docker/build.sh
   ```

3. **Run** an interactive shell. The container is removed when you exit.

   ```sh
   docker compose run -it --rm main
   # or (does not need .env)
   sh ./run1.sh
   ```

4. Inside the container, start an agent with `claude`, `codex`, or `opencode`,
   and sign in the first time you use it.

## Persistent mode

Keep one container running in the background and attach shells to it as needed:

```sh
# start
docker compose up -d

# open a shell (repeat for more shells)
docker compose exec main /launch.sh

# stop and remove the container
docker compose down
```

You can also open a shell with `docker exec -ti coding-agent-main-1 /launch.sh`.
That container name assumes the repository directory is called `coding-agent`.

Use `/launch.sh` rather than running `zsh` directly: it switches from root
to your user.

### Starting in a specific directory

`/launch.sh` takes one optional argument, the directory to start the shell in.
A relative path is resolved from your home directory in the container, and an
absolute path is used as is. Without an argument, the shell starts in your home
directory.

```sh
# start in working/my-project
docker compose exec main /launch.sh my-project

# the same, in a one-off container
docker compose run -it --rm main /launch.sh my-project
# or
sh ./run1.sh my-project
```

If the directory doesn't exist, the shell starts in your home directory instead.

### Using sudo

`sudo` asks for your container user's password. The default is `agentuser`.

To change it in a running container, run `passwd`. The change is lost when the
container is removed. To change the default, edit the `openssl passwd` line in
`docker/launch.sh` and rebuild the image.

## Files and persistence

- `working/` is mounted as your home directory in the container. Put projects
  there (e.g. `working/my-project`) so the agents can reach them. Its contents are
  ignored by git.
- Shell settings and agent logins and settings stored in the home directory
  persist in `working/`. Treat it as sensitive, since it may contain credentials.
- Anything outside the home directory, such as packages installed with `apt`,
  is lost when the container is removed. Add it to `docker/Dockerfile` to keep it.
- Each new container copies the default files from `/etc/skel` (such as
  `.bashrc` and `.profile`) into `working/` only if they don't exist there yet, so
  your customizations are kept. To restore a default, delete the file and start
  a new container.

## Configuration

`gen-dot-env.sh` writes these variables to `.env`; `run1.sh` passes the same
ones directly.

| Variable    | Meaning                                       |
|-------------|-----------------------------------------------|
| `_USERNAME` | User name created in the container            |
| `_USERID`   | UID of that user                              |
| `_GROUPID`  | GID of that user                              |
| `_HOME`     | Home path, and mount point for `working/`     |

To update the agents, rebuild without the cache: `docker compose build --no-cache`.

## Security notes

- `sudo` inside the container requires a password, but the default (`agentuser`)
  is public and also readable in `/launch.sh`, so it won't stop an agent that
  tries to use it. Run `passwd` in each new container if you want `sudo` to be
  restricted.
- The container has normal network access.
- Agents can modify or delete anything in `working/`, so keep backups or push your
  work to a remote.

## License

[MIT](LICENSE)
