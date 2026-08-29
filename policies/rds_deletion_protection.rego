package terraform

deny contains msg if {
    some resource in input.resource_changes

    resource.type == "aws_db_instance"

    resource.change.after.deletion_protection == false

    msg := sprintf(
        "RDS instance %q must have deletion protection enabled",
        [resource.address]
    )
}