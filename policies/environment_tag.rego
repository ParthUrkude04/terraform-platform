package terraform

deny contains msg if {
    some resource in input.resource_changes

    resource.mode == "managed"

    not resource.change.after.tags.Environment

    msg := sprintf(
        "Resource %q must have an Environment tag",
        [resource.address]
    )
}