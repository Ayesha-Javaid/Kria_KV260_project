# 2026-12-09T11:30:31.719332400
import vitis

client = vitis.create_client()
client.set_workspace(path="kria_hello_world_vitis")

comp = client.get_component(name="hello_world_application")
comp.build()

