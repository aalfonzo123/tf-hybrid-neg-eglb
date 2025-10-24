This is a demo of an external load balancer with a hybrid neg backend using a GCE VM. It is **not** the intended use of a hybrid neg, but it is useful as a proof of concept.

All resources are created in the current project. The only editable variables are for subnet CIDRs, there are no defaults for any variables.

The server VM uses a python script instead of a regular http server (i.e. apache) to avoid having to add a nat gateway.

![diagram](global_lb_neg.png)