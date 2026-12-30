# API reference

Public signatures, return values, options and failure behavior. `tools/check-public-surface.luau` checks that every public export has an entry here.

Examples assume `Compose = require "@compose/src/core"`, `TestScene = require "@compose/test-scene"`, `test = TestScene.create()`, `runtime = Compose.createRuntime(test.adapter)`, `Host = runtime.constructors`. Run owner-bound fragments inside a component or `Compose.withRootOwner`. Complete setups live in [`../examples/README.md`](../examples/README.md); contracts live in [`../tests`](../tests). Guides: [animation.md](animation.md), [design.md](design.md).

## Reactive state

[Reactive state API](api/reactive.md#reactive-state): [A value, or a source of one](api/reactive.md#a-value-or-a-source-of-one), [Type checking](api/reactive.md#type-checking), [`Compose.cell`](api/reactive.md#composecell), [`Compose.lazyCell`](api/reactive.md#composelazycell), [`Compose.sharedCell`](api/reactive.md#composesharedcell), [`Compose.formula`](api/reactive.md#composeformula), [`Compose.selector`](api/reactive.md#composeselector), [`Compose.map`](api/reactive.md#composemap), [`Compose.watch`](api/reactive.md#composewatch), [`Compose.accumulator`](api/reactive.md#composeaccumulator), [`Compose.reactor`](api/reactive.md#composereactor), [`Compose.sample`](api/reactive.md#composesample), [`Compose.isValue`](api/reactive.md#composeisvalue).

## Ownership

[Ownership API](api/ownership.md#ownership): [`Compose.createOwner`](api/ownership.md#composecreateowner), [`Compose.owner`](api/ownership.md#composeowner), [`Compose.withOwner`](api/ownership.md#composewithowner), [`Compose.bindOwner`](api/ownership.md#composebindowner), [`Compose.withRootOwner`](api/ownership.md#composewithrootowner), [`Compose.createRootOwner`](api/ownership.md#composecreaterootowner), [`Compose.currentOwner`](api/ownership.md#composecurrentowner), [`Compose.cleanup`](api/ownership.md#composecleanup), [Owner scheduler](api/ownership.md#owner-scheduler), [Ramp](api/ownership.md#ramp), [`Compose.createSlot`](api/ownership.md#composecreateslot), [`Compose.custodyOf`](api/ownership.md#composecustodyof).

## Composition

[Composition API](api/composition.md#composition): [`Compose.createRuntime`](api/composition.md#composecreateruntime), [Property readables](api/composition.md#property-readables), [Settled snapshots](api/composition.md#settled-snapshots), [Clocks](api/composition.md#clocks), [Frame bindings](api/composition.md#frame-bindings), [Sequences](api/composition.md#sequences), [`Compose.version`](api/composition.md#composeversion), [`Compose.labelOf`](api/composition.md#composelabelof), [`Compose.event`](api/composition.md#composeevent), [`Compose.property`](api/composition.md#composeproperty), [`Compose.group`](api/composition.md#composegroup), [Attributes](api/composition.md#attributes), [`Compose.static`](api/composition.md#composestatic).

## Structure

[Structure API](api/structure.md#structure): [`Compose.show`](api/structure.md#composeshow), [`Compose.presence`](api/structure.md#composepresence), [`Compose.switch`](api/structure.md#composeswitch), [`Compose.keyed`](api/structure.md#composekeyed), [`Compose.indexes`](api/structure.md#composeindexes), [`Compose.OrderedCollection`](api/structure.md#composeorderedcollection), [`Compose.SpatialCollection`](api/structure.md#composespatialcollection), [`Compose.TileCollection`](api/structure.md#composetilecollection), [`Compose.LayerStack`](api/structure.md#composelayerstack), [`Compose.MountBudget`](api/structure.md#composemountbudget), [`Compose.createFocusScope`](api/structure.md#composecreatefocusscope), [`Compose.focusNeighbor`](api/structure.md#composefocusneighbor), [`Compose.createPool`](api/structure.md#composecreatepool), [`Compose.createKeyedCache`](api/structure.md#composecreatekeyedcache), [`Compose.geometry`](api/structure.md#composegeometry), [`Compose.fragment`](api/structure.md#composefragment), [`Compose.portal`](api/structure.md#composeportal), [`Compose.boundary`](api/structure.md#composeboundary).

## Context

[Context and animation API](api/context.md#context): [`Compose.createContext`](api/context.md#composecreatecontext), [`Compose.createSharedResource`](api/context.md#composecreatesharedresource), [`Compose.easing`](api/context.md#composeeasing), [`Compose.cubicBezier`](api/context.md#composecubicbezier), [Reduced motion](api/context.md#reduced-motion), [`runtime.motion`](api/context.md#runtimemotion), [`Compose.numberCodec`](api/context.md#composenumbercodec), [`ComposeRoblox.codecs`](api/context.md#composerobloxcodecs), [`Compose.createSpringState`](api/context.md#composecreatespringstate), [`Compose.stepSpring`](api/context.md#composestepspring), [`Compose.springAtRest`](api/context.md#composespringatrest), [`Compose.springCoefficients`](api/context.md#composespringcoefficients).

## Diagnostics

[Diagnostics API](api/diagnostics.md#diagnostics): [`Compose.formatDiagnostic`](api/diagnostics.md#composeformatdiagnostic), [`Compose.parseDiagnostic`](api/diagnostics.md#composeparsediagnostic), [`Compose.setWorkCounters`](api/diagnostics.md#composesetworkcounters), [`Compose.readWorkCounters`](api/diagnostics.md#composereadworkcounters), [`Compose.resetWorkCounters`](api/diagnostics.md#composeresetworkcounters), [`Compose.setYieldChecking`](api/diagnostics.md#composesetyieldchecking), [`Compose.profile`](api/diagnostics.md#composeprofile), [`Compose.inspect`](api/diagnostics.md#composeinspect), [`Compose.outstandingMounts`](api/diagnostics.md#composeoutstandingmounts).

## `test-scene`

[Host API](api/hosts.md#test-scene): [`TestScene.create`](api/hosts.md#testscenecreate), [`RobloxEmulator.create`](api/hosts.md#robloxemulatorcreate).

## `src/roblox`

[Host API](api/hosts.md#srcroblox): [`ComposeRoblox.createRuntime`](api/hosts.md#composerobloxcreateruntime), [`ComposeRoblox.createHost`](api/hosts.md#composerobloxcreatehost), [`ComposeRoblox.animatableTypes`](api/hosts.md#composerobloxanimatabletypes), [`ComposeRoblox.cleanup`](api/hosts.md#composerobloxcleanup), [`ComposeRoblox.createCleanup`](api/hosts.md#composerobloxcreatecleanup), [`ComposeRoblox.createViewport`](api/hosts.md#composerobloxcreateviewport), [`ComposeRoblox.usableViewportSize`](api/hosts.md#composerobloxusableviewportsize), [`ComposeRoblox.preferredInput`](api/hosts.md#composerobloxpreferredinput), [`ComposeRoblox.reducedMotion`](api/hosts.md#composerobloxreducedmotion), [`ComposeRoblox.preferredInputSpec`](api/hosts.md#composerobloxpreferredinputspec).

## Authoring project trees

[Authoring API](api/authoring.md#authoring-project-trees): [`Author.set`](api/authoring.md#authorset), [`Author.validate`](api/authoring.md#authorvalidate), [`Author.digest`](api/authoring.md#authordigest), [`Author.coverage`](api/authoring.md#authorcoverage), [`Author.bake`](api/authoring.md#authorbake), [`authoring/design-views`](api/authoring.md#authoringdesign-views), [`Author.placement`](api/authoring.md#authorplacement), [`Author.projectTree`](api/authoring.md#authorprojecttree).

## Optional consumer lint

[Authoring API](api/authoring.md#optional-consumer-lint): [Design shorthand](api/authoring.md#design-shorthand), [Architectural parts](api/authoring.md#architectural-parts), [World visibility](api/authoring.md#world-visibility).

## Design

[Design API](api/design.md#design): [`Design.document`](api/design.md#designdocument), [`Design.datatype`](api/design.md#designdatatype), [Design contracts and types](api/design.md#design-contracts-and-types), [`Design.capturePlan`](api/design.md#designcaptureplan), [`Design.emit`](api/design.md#designemit), [`Design.parse`](api/design.md#designparse), [`Design.literal`](api/design.md#designliteral), [`Design.parseScene`](api/design.md#designparsescene), [`Design.parseLiteral`](api/design.md#designparseliteral), [`Design.render`](api/design.md#designrender), [`Design.extend`](api/design.md#designextend), [`design/roblox-3d-library`](api/design.md#designroblox-3d-library), [`Design.imports`](api/design.md#designimports), [`Design.variants`](api/design.md#designvariants), [`Design.assets`](api/design.md#designassets), [`Design.session`](api/design.md#designsession), [`Design.history`](api/design.md#designhistory), [`Design.link`](api/design.md#designlink).

## Design editor

[Design editor API](api/design-editor.md#design-editor): [`DesignEditor.devices`](api/design-editor.md#designeditordevices), [`DesignEditor.create`](api/design-editor.md#designeditorcreate), [`DesignEditor.kit`](api/design-editor.md#designeditorkit), [`DesignEditor.robloxLibrary`](api/design-editor.md#designeditorrobloxlibrary), [`DesignEditor.roblox3DLibrary`](api/design-editor.md#designeditorroblox3dlibrary), [`DesignEditor.roblox3DSchema`](api/design-editor.md#designeditorroblox3dschema), [`ComposeRoblox.designEnvironment`](api/design-editor.md#composerobloxdesignenvironment).
