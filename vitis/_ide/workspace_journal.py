# 2026-12-11T11:05:55.517817900
import vitis

client = vitis.create_client()
client.set_workspace(path="kria_hello_world_vitis")

comp = client.get_component(name="hello_world_application")
comp.build()

comp.build()

