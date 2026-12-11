# 2026-12-09T11:30:31.719332400
import vitis

client = vitis.create_client()
client.set_workspace(path="kria_hello_world_vitis")

comp = client.get_component(name="hello_world_application")
comp.build()

platform = client.get_component(name="kv260_hw_platform")
status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../../kria_counter/uart1_enabled.xsa")

status = platform.build()

domain = platform.get_domain(name="standalone_psu_cortexa53_0")

status = domain.set_config(option = "os", param = "standalone_stdin", value = "psu_uart_1")

status = domain.set_config(option = "os", param = "standalone_stdout", value = "psu_uart_1")

status = platform.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

status = platform.build()

comp.build()

comp.build()

