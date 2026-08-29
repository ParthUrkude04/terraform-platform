package terraform

deny contains msg if {
    some resource in input.resource_changes

    resource.type == "aws_security_group_rule"

    resource.change.after.type == "ingress"

    resource.change.after.cidr_blocks[_] == "0.0.0.0/0"

    resource.change.after.from_port != 80
    resource.change.after.from_port != 443

    msg := sprintf(
        "Security Group %q must not allow 0.0.0.0/0 on port %v",
        [resource.address, resource.change.after.from_port]
    )
}