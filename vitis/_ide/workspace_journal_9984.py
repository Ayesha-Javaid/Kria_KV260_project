# 2026-12-08T16:03:21.006033800
import vitis

client = vitis.create_client()
client.set_workspace(path="kria_hello_world_vitis")

platform = client.create_platform_component(name = "kv260_hw_platform",hw_design = "$COMPONENT_LOCATION/../../kria_counter/hello_world_project.xsa",os = "standalone",cpu = "psu_cortexa53_0",domain_name = "standalone_psu_cortexa53_0",architecture = "64-bit",compiler = "gcc")

platform = client.get_component(name="kv260_hw_platform")
status = platform.build()

comp = client.create_app_component(name="hello_world_application",platform = "$COMPONENT_LOCATION/../kv260_hw_platform/export/kv260_hw_platform/kv260_hw_platform.xpfm",domain = "standalone_psu_cortexa53_0")

comp = client.get_component(name="hello_world_application")
comp.build()

