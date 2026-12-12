{pkgs, ...}: {
  # U2F support
  security.pam.u2f.settings.cue = true;
  security.pam.services = {
    login.u2fAuth = true;
    sudo.u2fAuth = true;
    polkit-1.u2fAuth = true;
    gnomeKeyring.u2fAuth = true;
  };
  # Disabling user-namespace is possible by setting boot.kernel.sysctl."user.max_user_namespaces" to zero, 
  # but not generally advised, as browsers, like firefox and chrome, and many other user tools use namespaces for sandboxing.
  # security.unprivilegedUsernsClone = true;
  
  # rtkit is optional but recommended for pipewire
  security.rtkit.enable = true;
  security.polkit.enable = true;

  security.tpm2.enable = true;
}
