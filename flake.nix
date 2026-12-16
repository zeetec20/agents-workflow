{
  description = "Cross-agent workflows, hooks, rules, skills, and commands";

  outputs = { self }: {
    homeManagerModules.default = import ./nix/home-module.nix self;
  };
}
