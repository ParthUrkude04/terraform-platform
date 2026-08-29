package terraform

deny contains msg if {
    some resource in input.resource_changes
    resource.type == "aws_instance"
    startswith(resource.change.after.instance_type, "t2.")

    msg := sprintf(
        "EC2 instance %q must not use deprecated t2 instance type %q",
        [resource.address, resource.change.after.instance_type]
    )
}