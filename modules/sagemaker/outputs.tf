output "notebook_name" {
  value = try(aws_sagemaker_notebook_instance.ni[0].name, null)
}
