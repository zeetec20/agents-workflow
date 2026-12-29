self:
{ lib, ... }:

let
  agentNames = [
    "ask"
    "docsflow"
    "gitflow"
    "taskflow"
  ];

  commandNames = [
    "ask"
    "setup-atlassian"
  ];

  ruleNames = [
    "code-quality"
  ];

  skillNames = [
    "ask"
    "humanizer"
    "jira-mermaid-png"
    "setup-atlassian"
  ];

  mkTargetEntries =
    names: subdir: ext: roots:
    lib.foldl' (
      acc: name:
      acc
      // lib.listToAttrs (
        map (root: {
          name = "${root}/${name}${ext}";
          value = {
            source = "${self}/${subdir}/${name}${ext}";
            force = true;
          };
        }) roots
      )
    ) { } names;

  agentFiles = mkTargetEntries agentNames "agents" ".md" [
    ".agents/agents"
    ".gemini/agents"
    ".gemini/config/agents"
    ".gemini/antigravity-cli/agents"
    ".claude/agents"
  ];

  commandFiles = mkTargetEntries commandNames "commands" ".md" [
    ".agents/commands"
    ".gemini/commands"
    ".claude/commands"
  ];

  ruleFiles = mkTargetEntries ruleNames "rules" ".md" [
    ".agents/rules"
    ".gemini/rules"
    ".gemini/config/rules"
  ];

  skillFiles = mkTargetEntries skillNames "skills" "/SKILL.md" [
    ".agents/skills"
    ".gemini/skills"
    ".gemini/config/skills"
    ".gemini/antigravity-cli/skills"
    ".claude/skills"
  ];
in
{
  home.file =
    {
      ".agents/AGENTS.md" = {
        source = "${self}/AGENTS.md";
        force = true;
      };
      ".gemini/AGENTS.md" = {
        source = "${self}/AGENTS.md";
        force = true;
      };
      ".gemini/config/AGENTS.md" = {
        source = "${self}/AGENTS.md";
        force = true;
      };
      ".claude/CLAUDE.md" = {
        source = "${self}/AGENTS.md";
        force = true;
      };
      ".codex/AGENTS.md" = {
        source = "${self}/AGENTS.md";
        force = true;
      };
      ".config/opencode/AGENTS.md" = {
        source = "${self}/AGENTS.md";
        force = true;
      };
    }
    // agentFiles
    // commandFiles
    // ruleFiles
    // skillFiles;
}
