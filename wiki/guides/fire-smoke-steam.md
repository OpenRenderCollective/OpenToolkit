# Fire, Smoke, and Steam

Put real fluid effects in your mod: fire that licks and gives light, chimney smoke that drifts, steam that jets from a pipe. They are simulated in 3D by NVIDIA Flow inside OpenRemix and Remix Plus, so they cast shadows, flow around walls, and part when something moves through them.

!!! note "OpenRemix and Remix Plus"
    Effects show in the viewport and in games running OpenRemix or a Remix Plus with NVIDIA Flow. In Remix Plus they are off by default: put `rtx.flow.enable = True` into the game's `rtx.conf` (the viewport turns them on by itself), and place them on meshes, not on lights. RTX Remix ignores them, so a mod with effects still works there, without the effects.

## Adding an Effect

Click **Add effect** on the authoring toolbar and choose **Fire**, **Smoke**, or **Steam**.

- **With an object selected**, the effect is attached to it. On a captured mesh, every instance of that mesh in the game gets the effect: select a chimney, add **Smoke**, and every such chimney smokes.
- **With nothing selected**, it stands on the surface at the middle of the view, for testing. Attach it with **Pick parent in viewport** before you package: the game only loads effects that hang from a captured mesh or light.

In the viewport an effect is a small diamond (orange fire, grey smoke, white steam). Click it to select it; move it with the gizmo or `G`, `S`, and the axis locks.

## Properties

| Property | Meaning |
| --- | --- |
| **Effect** | Fire, Smoke, or Steam. |
| **On** | Turns it off without deleting it. |
| **Radius** | How wide the burning spot is, or the opening smoke leaves by. Shown as a ring in the viewport; scaling the object scales it. |
| **Strength** | `0` to `4`. How fiercely it burns, or how thick the smoke is. |
| **Shade** | Smoke and steam: `0` is black smoke, `1` white steam. |
| **Velocity** | Scene units a second along the object's own axes, for a jet. At `0` it rises by its own heat. |
| **Works within (m)** | How near the camera must be. The 12 nearest effects run at once. |

## Tips

- **Fire lights its surroundings by itself.** A light next to it doubles the light.
- **Steam needs light to look white.** Lit only by a dim lamp it is grey, as in life; add a sun or a brighter light before you change its shade.
- **Size matters more than strength.** A campfire is about 0.3 m in radius, a candle too small to simulate (keep it above 5 cm).
- **Cost:** a fire or a jet of steam is roughly 0.5 to 1.5 ms a frame on an RTX 5070. Several near each other cost little more than one.
- **See them react:** props, people, explosions, and bullets push smoke in game. Nothing needs to be set up for that.

<details markdown="1">
<summary>Technical details: what is written to USD</summary>

An effect is an `Xform` with plain attributes, so it can be written by hand or by other tools:

```usda
over "mesh_0123456789ABCDEF"
{
    def Xform "Smoke"
    {
        token openremix:flow:kind = "smoke"
        float openremix:flow:radius = 12
        float openremix:flow:strength = 1
        float openremix:flow:shade = 0.3
        float3 openremix:flow:velocity = (0, 0, 40)
        double3 xformOp:translate = (0, 0, 96)
        uniform token[] xformOpOrder = ["xformOp:translate"]
    }
}
```

The full list with types and defaults is in OpenRemix's [USD mods guide](https://github.com/OpenRenderCollective/OpenRemix/blob/main/docs/features/usd-mods.md#fire-smoke-and-steam).

</details>
