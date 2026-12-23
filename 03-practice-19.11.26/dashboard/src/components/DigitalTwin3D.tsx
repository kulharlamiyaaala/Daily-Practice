import React, { useEffect, useRef, useState } from 'react';
import * as THREE from 'three';
import { KilnStatus, SubsystemDetail } from '../types';
import { Eye, RotateCw, Thermometer, Gauge, Zap, Wind, ShieldAlert, Sparkles } from 'lucide-react';

interface Props {
  kilnStatus: KilnStatus | null;
}

interface EquipmentNode {
  id: string;
  name: string;
  type: string;
  meshName: string;
  position: [number, number, number];
  color: number;
}

const EQUIPMENT_NODES: EquipmentNode[] = [
  { id: 'KILN-01', name: 'Rotary Kiln (Core Island)', type: 'ROTARY_KILN', meshName: 'rotaryKiln', position: [0, 1.8, 0], color: 0xea580c },
  { id: 'PREHTR-01', name: 'Preheater 6-Stage Cyclone Tower', type: 'PREHEATER_CYCLONE', meshName: 'preheater', position: [-6.5, 3.5, 0], color: 0xf59e0b },
  { id: 'COOLER-01', name: 'Clinker Grate Cooler', type: 'CLINKER_COOLER', meshName: 'cooler', position: [6.2, 0.9, 0], color: 0xd97706 },
  { id: 'RAWMILL-01', name: 'Raw Material Vertical Roller Mill', type: 'RAW_MILL', meshName: 'rawMill', position: [-9.5, 1.5, -4], color: 0x0284c7 },
  { id: 'CRUSHER-01', name: 'Limestone Crusher & Conveyor', type: 'CRUSHER_CONVEYOR', meshName: 'crusher', position: [-13, 1.0, -4], color: 0x475569 },
  { id: 'SILO-CLINKER-01', name: 'Clinker Storage Silos (40k MT)', type: 'SILO_STORAGE', meshName: 'silos', position: [10.5, 3.0, -3], color: 0x64748b },
  { id: 'ESP-01', name: 'ESP Stack & Baghouse', type: 'ESP_BAGHOUSE', meshName: 'espStack', position: [-6.5, 3.5, 5], color: 0x10b981 }
];

export const DigitalTwin3D: React.FC<Props> = ({ kilnStatus }) => {
  const containerRef = useRef<HTMLDivElement>(null);
  const [selectedNode, setSelectedNode] = useState<EquipmentNode>(EQUIPMENT_NODES[0]);
  const [isRotating, setIsRotating] = useState(true);
  const [viewMode, setViewMode] = useState<'standard' | 'thermal'>('standard');

  const kilnMeshRef = useRef<THREE.Mesh | null>(null);
  const burningZoneRef = useRef<THREE.Mesh | null>(null);
  const sceneRef = useRef<THREE.Scene | null>(null);
  const cameraRef = useRef<THREE.PerspectiveCamera | null>(null);
  const rendererRef = useRef<THREE.WebGLRenderer | null>(null);

  useEffect(() => {
    const container = containerRef.current;
    if (!container) return;

    // 1. Scene & Camera Setup
    const width = container.clientWidth;
    const height = container.clientHeight;

    const scene = new THREE.Scene();
    sceneRef.current = scene;
    scene.background = new THREE.Color(0x090d16);
    scene.fog = new THREE.FogExp2(0x090d16, 0.025);

    const camera = new THREE.PerspectiveCamera(45, width / height, 0.1, 100);
    cameraRef.current = camera;
    camera.position.set(12, 11, 16);
    camera.lookAt(0, 1.5, 0);

    const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: false });
    rendererRef.current = renderer;
    renderer.setSize(width, height);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    renderer.shadowMap.enabled = true;
    renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    container.innerHTML = '';
    container.appendChild(renderer.domElement);

    // 2. Lighting Setup
    const ambientLight = new THREE.AmbientLight(0xffffff, 0.7);
    scene.add(ambientLight);

    const dirLight = new THREE.DirectionalLight(0xffffff, 1.2);
    dirLight.position.set(15, 25, 15);
    dirLight.castShadow = true;
    dirLight.shadow.mapSize.width = 1024;
    dirLight.shadow.mapSize.height = 1024;
    scene.add(dirLight);

    // Kiln Flame PointLight
    const flameLight = new THREE.PointLight(0xff5500, 3.5, 12);
    flameLight.position.set(2.5, 1.8, 0);
    scene.add(flameLight);

    // 3. Ground Plant Platform Grid
    const gridHelper = new THREE.GridHelper(36, 36, 0x1e293b, 0x0f172a);
    gridHelper.position.y = 0;
    scene.add(gridHelper);

    const groundGeo = new THREE.PlaneGeometry(36, 36);
    const groundMat = new THREE.MeshStandardMaterial({ color: 0x0d131f, roughness: 0.85, metalness: 0.15 });
    const ground = new THREE.Mesh(groundGeo, groundMat);
    ground.rotation.x = -Math.PI / 2;
    ground.position.y = -0.01;
    ground.receiveShadow = true;
    scene.add(ground);

    // -------------------------------------------------------------------------
    // 4. Procedural 3D Machinery Models
    // -------------------------------------------------------------------------
    const clickableObjects: THREE.Object3D[] = [];

    // --- A. Rotary Kiln ---
    const kilnGroup = new THREE.Group();
    kilnGroup.position.set(0, 1.8, 0);
    kilnGroup.rotation.z = -0.06; // Standard 3-4% industrial incline

    // Kiln Shell Cylinder
    const kilnGeo = new THREE.CylinderGeometry(0.75, 0.75, 11, 32);
    const kilnMat = new THREE.MeshStandardMaterial({
      color: 0x334155,
      roughness: 0.5,
      metalness: 0.7
    });
    const kilnMesh = new THREE.Mesh(kilnGeo, kilnMat);
    kilnMesh.rotation.z = Math.PI / 2;
    kilnMesh.castShadow = true;
    kilnMesh.userData = { nodeId: 'KILN-01' };
    kilnGroup.add(kilnMesh);
    kilnMeshRef.current = kilnMesh;
    clickableObjects.push(kilnMesh);

    // Burning Zone Thermal Glowing Collar
    const bzGeo = new THREE.CylinderGeometry(0.77, 0.77, 2.8, 32);
    const bzMat = new THREE.MeshStandardMaterial({
      color: 0xea580c,
      emissive: 0xff3300,
      emissiveIntensity: 0.75,
      roughness: 0.3
    });
    const bzMesh = new THREE.Mesh(bzGeo, bzMat);
    bzMesh.rotation.z = Math.PI / 2;
    bzMesh.position.x = 2.4;
    kilnGroup.add(bzMesh);
    burningZoneRef.current = bzMesh;

    // Kiln Support Piers & Riding Rings
    [-3.8, 0, 3.8].forEach(xPos => {
      const ringGeo = new THREE.TorusGeometry(0.85, 0.08, 16, 32);
      const ringMat = new THREE.MeshStandardMaterial({ color: 0x64748b, metalness: 0.8 });
      const ring = new THREE.Mesh(ringGeo, ringMat);
      ring.rotation.y = Math.PI / 2;
      ring.position.x = xPos;
      kilnGroup.add(ring);

      const pierGeo = new THREE.BoxGeometry(0.6, 2.0, 1.6);
      const pierMat = new THREE.MeshStandardMaterial({ color: 0x1e293b, roughness: 0.9 });
      const pier = new THREE.Mesh(pierGeo, pierMat);
      pier.position.set(xPos, -1.0, 0);
      pier.castShadow = true;
      scene.add(pier);
    });
    scene.add(kilnGroup);

    // --- B. Preheater 6-Stage Cyclone Tower ---
    const preheaterGroup = new THREE.Group();
    preheaterGroup.position.set(-6.5, 0, 0);

    // Tower Structure Frames
    const towerGeo = new THREE.BoxGeometry(2.4, 7.0, 2.4);
    const towerMat = new THREE.MeshStandardMaterial({ color: 0x1e293b, wireframe: false, roughness: 0.6 });
    const tower = new THREE.Mesh(towerGeo, towerMat);
    tower.position.y = 3.5;
    tower.castShadow = true;
    tower.userData = { nodeId: 'PREHTR-01' };
    preheaterGroup.add(tower);
    clickableObjects.push(tower);

    // Cyclone Cones (Stage 1 to 6)
    for (let c = 0; c < 4; c++) {
      const coneGeo = new THREE.ConeGeometry(0.65, 1.2, 16);
      const coneMat = new THREE.MeshStandardMaterial({ color: 0xf59e0b, roughness: 0.4, metalness: 0.5 });
      const cone = new THREE.Mesh(coneGeo, coneMat);
      cone.rotation.x = Math.PI;
      cone.position.set((c % 2 === 0 ? 0.9 : -0.9), 2.2 + c * 1.3, 0);
      preheaterGroup.add(cone);
    }
    scene.add(preheaterGroup);

    // Duct from Preheater to Kiln Feed Hood
    const feedDuctGeo = new THREE.CylinderGeometry(0.28, 0.28, 2.2, 16);
    const ductMat = new THREE.MeshStandardMaterial({ color: 0x475569 });
    const feedDuct = new THREE.Mesh(feedDuctGeo, ductMat);
    feedDuct.rotation.z = Math.PI / 3;
    feedDuct.position.set(-5.6, 2.6, 0);
    scene.add(feedDuct);

    // --- C. Clinker Grate Cooler ---
    const coolerGroup = new THREE.Group();
    coolerGroup.position.set(6.2, 0, 0);
    const coolerGeo = new THREE.BoxGeometry(3.6, 1.8, 2.2);
    const coolerMat = new THREE.MeshStandardMaterial({ color: 0xd97706, roughness: 0.5, metalness: 0.4 });
    const cooler = new THREE.Mesh(coolerGeo, coolerMat);
    cooler.position.y = 0.9;
    cooler.castShadow = true;
    cooler.userData = { nodeId: 'COOLER-01' };
    coolerGroup.add(cooler);
    clickableObjects.push(cooler);

    // Cooler Secondary Air Recuperation Duct
    const secAirDuct = new THREE.Mesh(new THREE.CylinderGeometry(0.3, 0.3, 1.8, 16), ductMat);
    secAirDuct.rotation.z = -Math.PI / 4;
    secAirDuct.position.set(-1.0, 1.8, 0);
    coolerGroup.add(secAirDuct);
    scene.add(coolerGroup);

    // --- D. Raw Mill Vertical Roller Mill & Conveyors ---
    const rawMillGroup = new THREE.Group();
    rawMillGroup.position.set(-9.5, 0, -4);
    const millBaseGeo = new THREE.CylinderGeometry(1.2, 1.4, 2.4, 24);
    const millMat = new THREE.MeshStandardMaterial({ color: 0x0284c7, metalness: 0.6, roughness: 0.4 });
    const rawMill = new THREE.Mesh(millBaseGeo, millMat);
    rawMill.position.y = 1.2;
    rawMill.castShadow = true;
    rawMill.userData = { nodeId: 'RAWMILL-01' };
    rawMillGroup.add(rawMill);
    clickableObjects.push(rawMill);

    // Separator Top Hood
    const separatorGeo = new THREE.ConeGeometry(0.9, 1.4, 16);
    const separator = new THREE.Mesh(separatorGeo, ductMat);
    separator.position.y = 2.8;
    rawMillGroup.add(separator);
    scene.add(rawMillGroup);

    // --- E. Crusher Island ---
    const crusherGroup = new THREE.Group();
    crusherGroup.position.set(-13, 0, -4);
    const crusherBox = new THREE.Mesh(new THREE.BoxGeometry(1.8, 1.6, 1.8), new THREE.MeshStandardMaterial({ color: 0x475569 }));
    crusherBox.position.y = 0.8;
    crusherBox.userData = { nodeId: 'CRUSHER-01' };
    crusherGroup.add(crusherBox);
    clickableObjects.push(crusherBox);

    // Conveyor Belt Bridge
    const conveyorGeo = new THREE.BoxGeometry(3.5, 0.15, 0.6);
    const conveyor = new THREE.Mesh(conveyorGeo, new THREE.MeshStandardMaterial({ color: 0x111827 }));
    conveyor.position.set(2.0, 0.9, 0);
    conveyor.rotation.z = -0.1;
    crusherGroup.add(conveyor);
    scene.add(crusherGroup);

    // --- F. Clinker & Fly Ash Silos ---
    const silosGroup = new THREE.Group();
    silosGroup.position.set(10.5, 0, -3);

    [-1.2, 1.2].forEach((xOffset, idx) => {
      const siloCyl = new THREE.Mesh(
        new THREE.CylinderGeometry(1.0, 1.0, 5.0, 24),
        new THREE.MeshStandardMaterial({ color: 0x64748b, roughness: 0.7 })
      );
      siloCyl.position.set(xOffset, 2.5, 0);
      siloCyl.castShadow = true;
      siloCyl.userData = { nodeId: 'SILO-CLINKER-01' };
      silosGroup.add(siloCyl);
      clickableObjects.push(siloCyl);

      const roofCone = new THREE.Mesh(
        new THREE.ConeGeometry(1.05, 0.8, 24),
        new THREE.MeshStandardMaterial({ color: 0x334155 })
      );
      roofCone.position.set(xOffset, 5.4, 0);
      silosGroup.add(roofCone);
    });
    scene.add(silosGroup);

    // --- G. Baghouse & ESP Chimney Stack ---
    const espGroup = new THREE.Group();
    espGroup.position.set(-6.5, 0, 5);
    const espBox = new THREE.Mesh(new THREE.BoxGeometry(2.5, 2.5, 2.0), new THREE.MeshStandardMaterial({ color: 0x065f46 }));
    espBox.position.y = 1.25;
    espBox.userData = { nodeId: 'ESP-01' };
    espGroup.add(espBox);
    clickableObjects.push(espBox);

    const stackGeo = new THREE.CylinderGeometry(0.35, 0.5, 6.5, 24);
    const stackMat = new THREE.MeshStandardMaterial({ color: 0x047857 });
    const stack = new THREE.Mesh(stackGeo, stackMat);
    stack.position.set(1.5, 3.25, 0);
    espGroup.add(stack);
    scene.add(espGroup);

    // -------------------------------------------------------------------------
    // 5. Raycaster / Equipment Click Selection
    // -------------------------------------------------------------------------
    const raycaster = new THREE.Raycaster();
    const mouse = new THREE.Vector2();

    const handlePointerDown = (event: MouseEvent) => {
      const rect = renderer.domElement.getBoundingClientRect();
      mouse.x = ((event.clientX - rect.left) / rect.width) * 2 - 1;
      mouse.y = -((event.clientY - rect.top) / rect.height) * 2 + 1;

      raycaster.setFromCamera(mouse, camera);
      const intersects = raycaster.intersectObjects(clickableObjects, true);

      if (intersects.length > 0) {
        let hitObj: THREE.Object3D | null = intersects[0].object;
        while (hitObj && !hitObj.userData?.nodeId && hitObj.parent) {
          hitObj = hitObj.parent;
        }
        if (hitObj?.userData?.nodeId) {
          const matched = EQUIPMENT_NODES.find(n => n.id === hitObj?.userData.nodeId);
          if (matched) {
            setSelectedNode(matched);
          }
        }
      }
    };

    renderer.domElement.addEventListener('pointerdown', handlePointerDown);

    // -------------------------------------------------------------------------
    // 6. Simple Interactive Orbit Controls
    // -------------------------------------------------------------------------
    let isDragging = false;
    let prevMouseX = 0;
    let prevMouseY = 0;
    let spherical = { radius: 24, theta: 0.8, phi: 1.1 };

    const updateCameraPos = () => {
      camera.position.x = spherical.radius * Math.sin(spherical.phi) * Math.sin(spherical.theta);
      camera.position.y = spherical.radius * Math.cos(spherical.phi);
      camera.position.z = spherical.radius * Math.sin(spherical.phi) * Math.cos(spherical.theta);
      camera.lookAt(0, 2.0, 0);
    };
    updateCameraPos();

    const onMouseDown = (e: MouseEvent) => {
      if (e.button === 0) {
        isDragging = true;
        prevMouseX = e.clientX;
        prevMouseY = e.clientY;
      }
    };
    const onMouseMove = (e: MouseEvent) => {
      if (isDragging) {
        const deltaX = e.clientX - prevMouseX;
        const deltaY = e.clientY - prevMouseY;
        prevMouseX = e.clientX;
        prevMouseY = e.clientY;

        spherical.theta -= deltaX * 0.007;
        spherical.phi = Math.max(0.2, Math.min(Math.PI / 2 - 0.05, spherical.phi - deltaY * 0.007));
        updateCameraPos();
      }
    };
    const onMouseUp = () => { isDragging = false; };
    const onWheel = (e: WheelEvent) => {
      e.preventDefault();
      spherical.radius = Math.max(8, Math.min(45, spherical.radius + e.deltaY * 0.02));
      updateCameraPos();
    };

    renderer.domElement.addEventListener('mousedown', onMouseDown);
    window.addEventListener('mousemove', onMouseMove);
    window.addEventListener('mouseup', onMouseUp);
    renderer.domElement.addEventListener('wheel', onWheel, { passive: false });

    // -------------------------------------------------------------------------
    // 7. Animation Loop
    // -------------------------------------------------------------------------
    let animationFrameId: number;
    let clock = new THREE.Clock();

    const animate = () => {
      animationFrameId = requestAnimationFrame(animate);
      const elapsedTime = clock.getElapsedTime();

      // Rotate Kiln Cylinder continuously
      if (kilnMeshRef.current && isRotating) {
        kilnMeshRef.current.rotation.y += 0.015;
      }

      // Pulse Flame glow
      if (burningZoneRef.current) {
        const flamePulse = 0.65 + Math.sin(elapsedTime * 6) * 0.2;
        (burningZoneRef.current.material as THREE.MeshStandardMaterial).emissiveIntensity = flamePulse;
        flameLight.intensity = 2.5 + flamePulse * 1.5;
      }

      renderer.render(scene, camera);
    };
    animate();

    // Resize Handler
    const handleResize = () => {
      if (!container) return;
      const w = container.clientWidth;
      const h = container.clientHeight;
      camera.aspect = w / h;
      camera.updateProjectionMatrix();
      renderer.setSize(w, h);
    };
    window.addEventListener('resize', handleResize);

    return () => {
      window.removeEventListener('resize', handleResize);
      renderer.domElement.removeEventListener('pointerdown', handlePointerDown);
      renderer.domElement.removeEventListener('mousedown', onMouseDown);
      window.removeEventListener('mousemove', onMouseMove);
      window.removeEventListener('mouseup', onMouseUp);
      renderer.domElement.removeEventListener('wheel', onWheel);
      cancelAnimationFrame(animationFrameId);
      renderer.dispose();
    };
  }, [isRotating]);

  // Telemetry details for the selected equipment
  const activeSubsystem: SubsystemDetail | undefined = 
    selectedNode.id === 'KILN-01' 
      ? {
          equipment_id: 'KILN-01',
          temperature: kilnStatus?.burning_zone_temp_c ?? 1465.8,
          pressure: kilnStatus?.hood_pressure_mbar ?? -1.92,
          power_kw: kilnStatus?.drive_power_kw ?? 690.4,
          feed_rate_tph: kilnStatus?.feed_rate_tph ?? 248.0,
          vibration: kilnStatus?.vibration_mms ?? 1.5,
          timestamp: kilnStatus?.last_updated ?? new Date().toISOString(),
          metrics: {
            shell_temp_c: kilnStatus?.shell_temp_c ?? 315.6,
            kiln_rpm: kilnStatus?.kiln_rpm ?? 4.20,
            secondary_air_temp_c: kilnStatus?.secondary_air_temp_c ?? 1025.5
          }
        }
      : kilnStatus?.subsystems_snapshot[selectedNode.type];

  return (
    <div className="bg-[#0f172a] border border-slate-800 rounded-xl overflow-hidden flex flex-col relative shadow-xl">
      {/* Header Controls */}
      <div className="flex items-center justify-between px-4 py-2.5 border-b border-slate-800 bg-[#090d16]/80 backdrop-blur z-10">
        <div className="flex items-center gap-2">
          <Sparkles className="w-4 h-4 text-amber-400" />
          <span className="text-xs font-bold uppercase tracking-wider text-slate-200">
            3D Plant Digital Twin SCADA
          </span>
          <span className="bg-emerald-500/10 text-emerald-400 text-[10px] px-2 py-0.5 rounded-full font-mono border border-emerald-500/30">
            LIVE STREAMING
          </span>
        </div>

        <div className="flex items-center gap-2">
          {/* Quick Node Selector Pills */}
          <div className="hidden lg:flex items-center gap-1">
            {EQUIPMENT_NODES.map(node => (
              <button
                key={node.id}
                onClick={() => setSelectedNode(node)}
                className={`text-[10px] px-2 py-1 rounded transition-colors ${
                  selectedNode.id === node.id 
                    ? 'bg-amber-500 text-slate-900 font-bold' 
                    : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800'
                }`}
              >
                {node.name.split(' ')[0]}
              </button>
            ))}
          </div>

          <button
            onClick={() => setIsRotating(!isRotating)}
            className={`p-1.5 rounded text-xs border ${
              isRotating ? 'border-amber-500/50 text-amber-400 bg-amber-500/10' : 'border-slate-700 text-slate-400'
            }`}
            title="Toggle Kiln Rotation"
          >
            <RotateCw className="w-3.5 h-3.5" />
          </button>
        </div>
      </div>

      {/* 3D WebGL Canvas Container */}
      <div className="relative w-full h-[400px]">
        <div ref={containerRef} className="w-full h-full cursor-grab active:cursor-grabbing" />

        {/* Selected Equipment Telemetry Overlay HUD */}
        <div className="absolute top-3 left-3 bg-[#090d16]/90 border border-slate-700/80 rounded-lg p-3.5 backdrop-blur-md max-w-xs shadow-2xl pointer-events-auto">
          <div className="flex items-center justify-between gap-2 mb-2 border-b border-slate-800 pb-1.5">
            <div>
              <div className="text-[10px] text-amber-400 font-mono uppercase">{selectedNode.type}</div>
              <div className="text-xs font-bold text-slate-100">{selectedNode.name}</div>
            </div>
            <span className="text-[10px] font-mono bg-slate-800 text-slate-300 px-1.5 py-0.5 rounded">
              {selectedNode.id}
            </span>
          </div>

          <div className="grid grid-cols-2 gap-2 text-xs">
            {activeSubsystem?.temperature !== null && activeSubsystem?.temperature !== undefined && (
              <div className="bg-slate-900/80 p-2 rounded border border-slate-800">
                <div className="text-[10px] text-slate-400 flex items-center gap-1">
                  <Thermometer className="w-3 h-3 text-orange-400" /> Temp
                </div>
                <div className="text-sm font-bold text-orange-400 font-mono">
                  {activeSubsystem.temperature.toFixed(1)} °C
                </div>
              </div>
            )}

            {activeSubsystem?.power_kw !== null && activeSubsystem?.power_kw !== undefined && (
              <div className="bg-slate-900/80 p-2 rounded border border-slate-800">
                <div className="text-[10px] text-slate-400 flex items-center gap-1">
                  <Zap className="w-3 h-3 text-yellow-400" /> Power
                </div>
                <div className="text-sm font-bold text-yellow-400 font-mono">
                  {activeSubsystem.power_kw.toFixed(0)} kW
                </div>
              </div>
            )}

            {activeSubsystem?.feed_rate_tph !== null && activeSubsystem?.feed_rate_tph !== undefined && activeSubsystem.feed_rate_tph > 0 && (
              <div className="bg-slate-900/80 p-2 rounded border border-slate-800">
                <div className="text-[10px] text-slate-400 flex items-center gap-1">
                  <Gauge className="w-3 h-3 text-cyan-400" /> Feed
                </div>
                <div className="text-sm font-bold text-cyan-400 font-mono">
                  {activeSubsystem.feed_rate_tph.toFixed(0)} T/h
                </div>
              </div>
            )}

            {activeSubsystem?.vibration !== null && activeSubsystem?.vibration !== undefined && (
              <div className="bg-slate-900/80 p-2 rounded border border-slate-800">
                <div className="text-[10px] text-slate-400 flex items-center gap-1">
                  <Wind className="w-3 h-3 text-indigo-400" /> Vibration
                </div>
                <div className="text-sm font-bold text-indigo-400 font-mono">
                  {activeSubsystem.vibration.toFixed(2)} mm/s
                </div>
              </div>
            )}
          </div>

          {/* Additional Dynamic Metrics */}
          {activeSubsystem?.metrics && Object.keys(activeSubsystem.metrics).length > 0 && (
            <div className="mt-2 pt-2 border-t border-slate-800/80 text-[10px] text-slate-300 font-mono space-y-0.5">
              {Object.entries(activeSubsystem.metrics).slice(0, 3).map(([key, val]) => (
                <div key={key} className="flex justify-between">
                  <span className="text-slate-500">{key.replace(/_/g, ' ')}:</span>
                  <span className="text-amber-300 font-semibold">{String(val)}</span>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* View Controls Hint */}
        <div className="absolute bottom-3 right-3 text-[10px] text-slate-500 bg-[#090d16]/80 px-2 py-1 rounded backdrop-blur border border-slate-800 pointer-events-none">
          Click equipment to inspect • Drag to rotate • Scroll to zoom
        </div>
      </div>
    </div>
  );
};
