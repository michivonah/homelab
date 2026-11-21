# For debugging (list all available cloud images)
# All image families: https://docs.oracle.com/en-us/iaas/images/
# output "oci_images" {
#   value = [
#     for img in data.oci_core_images.image.images : {
#       id           = img.id
#       display_name = img.display_name
#       created      = img.time_created
#     }
#   ]
# }