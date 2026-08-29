package main

encryption_exists if {
    some encryption in input.resource_changes
    encryption.type == "aws_s3_bucket_server_side_encryption_configuration"
    encryption.change.actions[_] == "create"
}

deny contains msg if {
    some bucket in input.resource_changes
    bucket.type == "aws_s3_bucket"
    bucket.change.actions[_] == "create"

    not encryption_exists

    msg := sprintf(
        "S3 bucket %q must have server-side encryption enabled",
        [bucket.address]
    )
}