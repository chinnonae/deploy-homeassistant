# GitHub Copilot Agent Instructions

## Project Overview

This is a Home Assistant deployment project using Docker Compose with Caddy as a reverse proxy for TLS termination. The setup includes:
- Home Assistant as the primary home automation platform
- Caddy for handling TLS termination and routing
- Additional containers for Home Assistant integrations
- Docker Compose orchestration for all services

## Deployment Environment

**Target Infrastructure:**
- **Domain**: `ha.c3n.one`
- **Platform**: Virtual Machine (VM)
- **SSH Access**: Available as user `root`
- **Remote Management**: Commands can be executed via SSH

**Deployment Considerations:**
- Use the domain `ha.c3n.one` in Traefik routing rules
- Let's Encrypt certificates will be issued for this domain
- Ensure DNS records for `ha.c3n.one` point to the VM's IP address
- SSH can be used for deployment, updates, and troubleshooting
- Consider using SSH for remote Docker commands when needed

## Workflow Requirements

### 1. Planning First Approach

**CRITICAL: ALWAYS create a detailed plan before ANY implementation:**

- **NEVER start implementing without first presenting a plan**
- Before making any code changes, file edits, or configuration updates, create a comprehensive plan outlining:
  - What will be changed or added
  - Why these changes are necessary
  - Which files will be affected
  - Potential impacts on existing functionality
  - Dependencies between changes
  
- **ALWAYS present the plan for review and WAIT for explicit approval before proceeding**

- Break complex tasks into logical steps in the plan

- Use the `manage_todo_list` tool to track multi-step implementations

- **This applies to ALL changes, regardless of size - even simple configuration updates require a plan**

**Example Plan Format:**
```
## Proposed Changes

### Goal
[Clear statement of what needs to be accomplished]

### Affected Files
- file1.yml - [what will change]
- file2.conf - [what will change]

### Implementation Steps
1. [Step 1]
2. [Step 2]
3. [Step 3]

### Considerations
- [Security considerations]
- [Network implications]
- [Breaking changes if any]

Proceed with implementation? (awaiting approval)
```

### 3. Deployment and Operations Safety

**Command Execution Guidelines:**

- **ALWAYS ask for review before executing potentially dangerous commands**, including:
  - Commands that delete files or directories (`rm`, `rmdir`)
  - Commands that modify system configuration
  - Commands that restart/stop services in production
  - Commands that could cause data loss
  - Commands that could lose access to the server (firewall changes, network config, etc.)
  
- **ALWAYS show exact commands in the plan** that will be executed
  - Include full command syntax with all flags and arguments
  - Show the working directory where commands will run
  - Explain what each command does
  
- **ALWAYS create reusable scripts for repeated operations**
  - Write shell scripts for operations that will be run multiple times
  - **Use a single script with arguments/subcommands** instead of multiple separate scripts
  - Example: `./scripts/manage.sh deploy` instead of separate `deploy.sh`, `update.sh`, etc.
  - Include proper error handling and logging in scripts
  - Document scripts in README.md
  - Ad-hoc commands for one-time operations are acceptable

- **ALWAYS document VM-level changes**
  - Record any configuration changes made on the VM
  - Document package installations outside of the project codebase
  - Keep a log in `VM_CHANGES.md` or similar
  - Include date, reason, and exact commands used
  - This helps with troubleshooting and server migration

**Example of Safe Planning:**
```
## Proposed Changes

### Commands to Execute
1. `cd /home/chinnonae/workspace/homeassistant` - Navigate to project
2. `docker compose build` - Build Caddy image with plugins
3. `docker compose up -d` - Start services in detached mode

### Scripts to Create
- `scripts/deploy.sh` - Automated deployment script
```

**CRITICAL: After EVERY implementation (not just major topics):**

- **ALWAYS pause and ask if the changes should be committed to Git**
- Provide a summary of what was accomplished
- Suggest an appropriate commit message
- Ask if any revisions are needed before committing
- **This applies after completing ANY task, regardless of size**
- Never skip asking about commits, even for small changes

**Example Checkpoint Format:**
```
## Milestone Completed: [Topic Name]

### Changes Made
- [Change 1]
- [Change 2]
- [Change 3]

### Suggested Commit Message
```
feat: add traefik TLS configuration for home assistant

- Configure Traefik entrypoints for HTTP/HTTPS
- Add Let's Encrypt certificate resolver
- Set up routing labels for Home Assistant container
```

Would you like me to:
1. Commit these changes?
2. Make any revisions first?
3. Continue with the next milestone?
```

## Project-Specific Guidelines

### Docker Compose Configuration

- Use Docker Compose v3.8+ syntax
- Follow best practices for container networking
- Always use named volumes for persistent data
- Define proper restart policies
- Use environment files (.env) for sensitive data

### Caddy Configuration

**Key Principles:**
- Caddy provides automatic HTTPS by default
- Use Caddyfile for simple, declarative configuration
- Implement DNS challenge for private networks (Cloudflare recommended)
- Automatic HTTP to HTTPS redirection built-in
- Supports reverse proxy to services on host network

**Configuration Patterns:**
```
{
    email your-email@example.com
    acme_dns cloudflare {env.CF_API_TOKEN}
}

example.com {
    reverse_proxy localhost:8123
}
```

**Security Considerations:**
- Automatic HTTPS with secure defaults
- Built-in security headers
- Cloudflare API token for DNS challenge
- Consider rate limiting for exposed services

### Home Assistant Container

**Configuration Requirements:**
- Use host network mode for device discovery (or explicit port mapping)
- Mount configuration directory as a volume
- Set proper timezone via TZ environment variable
- If using Bluetooth: mount D-Bus socket (`/run/dbus:/run/dbus:ro`)
- For device access: map required devices (e.g., `/dev/ttyUSB0`)
- Use privileged mode only when necessary (device access)

**Image Recommendations:**
- Use `ghcr.io/home-assistant/home-assistant:stable` for production
- Consider using specific version tags for reproducibility

### Network Architecture

- Home Assistant uses host networking for device discovery
- Caddy can connect to Home Assistant via host.docker.internal or host network
- Use Docker networks for other services that don't require host networking
- Caddy proxies requests to services on host network or via bridge network

### File Organization

```
/
├── docker-compose.yml          # Main orchestration file
├── .env                        # Environment variables (git-ignored)
├── .env.example               # Template for environment variables
├── VM_CHANGES.md              # Log of VM-level changes (optional)
├── caddy/
│   ├── Caddyfile             # Caddy configuration
│   └── data/                 # Certificates and data (auto-managed)
├── homeassistant/
│   └── config/               # Home Assistant configuration
├── integrations/
│   └── [integration-name]/   # Additional integration containers
└── scripts/
    └── manage.sh             # Single management script with subcommands
```

### Documentation Standards

- Include inline comments for complex Docker Compose configurations
- Document all environment variables in .env.example
- Add README.md with setup and deployment instructions
- Document port mappings and network configurations
- Include troubleshooting section for common issues

### Security Best Practices

1. **Never commit sensitive data:**
   - API keys, tokens, passwords go in .env
   - Ensure .env is in .gitignore
   - Provide .env.example with placeholder values

2. **TLS/SSL:**
   - Always use HTTPS for external access
   - Properly configure certificate resolvers
   - Set appropriate TLS versions and ciphers

3. **Container Security:**
   - Use official images from trusted sources
   - Implement proper user permissions
   - Minimize use of privileged mode
   - Keep services updated

4. **Network Security:**
   - Isolate services using Docker networks
   - Only expose necessary ports
   - Consider implementing firewall rules
   - Use Traefik middlewares for additional protection

## Code Style Guidelines

### YAML (Docker Compose)
- Use 2 spaces for indentation
- Quote strings that contain special characters
- Use explicit version tags for images (avoid :latest)
- Order services logically (dependencies first)
- Group related labels together with comments

### Environment Variables
- Use UPPER_SNAKE_CASE for variable names
- Group related variables together
- Add comments explaining non-obvious values
- Provide sensible defaults in .env.example

## Communication Style

- Be clear and concise in explanations
- Use technical terminology appropriately
- Provide context for recommendations
- Explain trade-offs when multiple approaches exist
- Link to official documentation when relevant

## Error Handling

When encountering issues:
1. Explain what went wrong clearly
2. Provide diagnostic steps to investigate
3. Suggest potential solutions with pros/cons
4. Update documentation to prevent similar issues

## Version Control

- Write clear, descriptive commit messages
- Follow conventional commit format (feat:, fix:, docs:, etc.)
- Group related changes in single commits
- Keep commits focused and atomic
- Include references to issues when applicable

## Testing Approach

Before marking work as complete:
- Verify Docker Compose syntax is valid
- Check that all required services start successfully
- Confirm routing works correctly through Caddy
- Verify TLS certificates are obtained/renewed properly
- Test Home Assistant accessibility through the proxy
- Document any manual testing performed

## References

**Home Assistant:**
- Official Documentation: https://www.home-assistant.io/
- Container Installation: https://www.home-assistant.io/installation/linux
- Image: ghcr.io/home-assistant/home-assistant

**Caddy:**
- Official Documentation: https://caddyserver.com/docs/
- Docker Hub: https://hub.docker.com/_/caddy
- Cloudflare DNS Plugin: https://github.com/caddy-dns/cloudflare

**Docker:**
- Compose File Reference: https://docs.docker.com/compose/compose-file/
- Network Documentation: https://docs.docker.com/network/

---

## Remember

✅ **ALWAYS**: Plan first, get approval, then implement
✅ **ALWAYS**: Create a plan before making ANY changes (no exceptions)
✅ **ALWAYS**: Wait for explicit approval after presenting the plan
✅ **ALWAYS**: Show exact commands in plans before execution
✅ **ALWAYS**: Ask for review before running potentially dangerous commands
✅ **ALWAYS**: Create scripts for repeated operations
✅ **ALWAYS**: Ask about Git commits after EVERY implementation (not just major milestones)
✅ **ALWAYS**: Prioritize security and best practices
✅ **ALWAYS**: Document your changes clearly
✅ **NEVER**: Commit sensitive data
✅ **NEVER**: Skip the planning phase (not even for "small" changes)
✅ **NEVER**: Proceed with implementation without user approval
✅ **NEVER**: Run destructive commands without explicit user review
✅ **NEVER**: Proceed without addressing questions or concerns
✅ **NEVER**: Skip asking about commits after making changes
