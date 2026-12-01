{lib, ...}: {
  boot.kernel.sysctl = {
    "net.ipv4.tcp_fastopen" = 3;

    # https://wiki.archlinux.org/title/Sysctl#Tweak_the_pending_connection_handling
    "net.ipv4.tcp_tw_reuse" = 1;
    "net.ipv4.tcp_fin_timeout" = lib.mkDefault 10;
    # net.ipv4.tcp_max_tw_buckets - The default value of NR_FILE*2 is adjusted depending on the memory in the system

    # BDP calculations
    # the optimal buffer size should be twice the BDP.
    # Since ping is already rtt, and rtt is 2 * delay,
    # the optimal buffer size is bandwidth * rtt.
    # https://fasterdata.es.net/host-tuning/background/

    # Increase Linux autotuning TCP buffer limits
    # Set max to 16MB for 1GE and 32M (33554432) or 54M (56623104) for 10GE
    # Don't set tcp_mem itself! Let the kernel scale it based on RAM.
    # allow buffers up to 16MB
    "net.core.rmem_max" = 16777216;
    "net.core.wmem_max" = 16777216;

    # For UDP, buffer size is not related to RTT the way TCP is,
    # but the defaults are still not large enough. Setting the
    # socket buffer to 4M seems to help a lot in most cases
    # https://fasterdata.es.net/host-tuning/linux/udp-tuning/
    "net.core.rmem_default" = 4194304;
    "net.core.wmem_default" = 4194304;

    # max - 220 ms, 300mbps = 8.25 mb = 8250000
    # default - 0.8 ms, 1 gbps = 0.01 mb = 100000
    # min - 250mb per hour, 15ms, 55kbps = 1040
    # Cannot be set below 4096
    "net.ipv4.tcp_rmem" = "4096 131072 16777216";
    "net.ipv4.tcp_wmem" = "4096 131072 16777216";

    # Under certain, BBR may retry more packets because
    # it doesn't consider packet loss as congestion. However,
    # it increases throughput when the buffer isn't constrained.
    "net.ipv4.tcp_congestion_control" = "bbr";
  };

  # use BBRv3
  boot.kernelModules = ["tcp_bbr3"];
}
