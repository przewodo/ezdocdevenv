function streetMap(outside, venue, offset, radius, radiusMeters, meters, failed){
  // Blocos em coordenadas locais. As ruas são os intervalos entre as quadras.
  const footprints = [
    'M9 10h34v18H32v12H9ZM50 10h28v33H50ZM85 10h26v14h19v24H85ZM12 49h41v25H37v16H12ZM60 53h22v37H60ZM90 59h40v31h-18V78H90Z',
    'M10 10h26v36H10ZM45 10h33v16h-9v11H45ZM88 10h42v40H95V38h-7ZM10 55h15v18h34v17H10ZM39 48h39v19H39ZM88 60h42v30H88Z',
    'M9 9h55v20H49v15H9ZM72 10h23v25H72ZM106 10h24v42h-24ZM10 54h31v36H10ZM50 54h17V43h29v46H50ZM108 60h22v30h-22Z',
    'M10 10h44v18H38v30H10ZM64 10h25v40H64ZM97 10h33v26H97ZM9 67h37v23H9ZM55 60h25v30H55ZM93 47h37v43H93V77h13V60H93Z',
    'M10 10h25v28h31v19H10ZM46 10h23v17H46ZM80 10h49v45h-20V31H80ZM10 66h23v24H10ZM45 66h47v24H45ZM104 64h26v26h-26Z'
  ];
  const park = `<path fill="none" stroke="var(--map-park-trail)" stroke-width="4" d="M1 122L64 69Q87 53 139 20M19 0Q27 45 64 69T123 140"/>
    <circle cx="64" cy="69" r="15" fill="var(--map-park-trail)"/><circle cx="64" cy="69" r="9" fill="var(--map-park-water)"/>
    <path fill="var(--map-park-grove)" d="M7 34Q17 10 30 38T57 59Q62 71 29 87T7 34M104 112Q93 71 115 53T134 98Q125 132 104 112"/>
    <g fill="var(--map-park-tree)"><circle cx="24" cy="50" r="10"/><circle cx="36" cy="62" r="7"/><circle cx="18" cy="69" r="7"/><circle cx="110" cy="76" r="8"/><circle cx="122" cy="66" r="7"/><circle cx="119" cy="91" r="8"/><circle cx="64" cy="24" r="7"/><circle cx="82" cy="116" r="7"/></g>`;
  let blocks = '';
  const xs=[-64,60,246,416,576,739], ys=[-145,-21,109,286,414,570];
  for(let j=0;j<ys.length-1;j++){
    for(let i=0;i<xs.length-1;i++){
      const x=xs[i]+10, y=ys[j]+(j===3?26:10);
      const w=xs[i+1]-10-x, h=ys[j+1]-(j===2?26:10)-y;
      const green=(i===3&&j===2)||(i===0&&j===1);
      const item=green?park:`<path d="${footprints[(i+2*j)%5]}" fill="var(--map-building)" stroke="var(--map-building-edge)" stroke-linejoin="round" stroke-width="2.5"/>`;
      blocks+=`<g transform="translate(${x} ${y})"><rect width="${w}" height="${h}" rx="8" fill="${green?'var(--map-park)':'var(--map-block)'}" stroke="${green?'var(--map-park-edge)':'var(--map-block-edge)'}" stroke-width="1.4"/><g transform="scale(${w/140} ${h/(green?140:100)})">${item}</g></g>`;
    }
  }
  // Leitura de distância e raio compartilham a mesma escala.
  const cx=outside?245:302, cy=205;
  const angle=outside ? .16 : .71, length=offset;
  const px=cx+length*Math.cos(angle), py=cy+length*Math.sin(angle);
  const color=outside?'var(--map-outside)':'var(--map-user)', ink=outside?'var(--map-outside-name)':'var(--map-user-name)';
  const shadow='style="filter:drop-shadow(0px 2px 4px var(--map-shadow))"';
  const venueWidth=Math.max(150,Math.min(244,venue.length*12.85+37));
  const fit=venue.length>16?'textLength="214" lengthAdjust="spacingAndGlyphs"':'';
  return `<svg viewBox="0 0 660 400" preserveAspectRatio="xMidYMid meet" xmlns="http://www.w3.org/2000/svg" font-family="Inter,Arial,sans-serif" text-anchor="middle">
    <rect width="660" height="400" fill="var(--map-road)"/>
    <g transform="rotate(-15 330 200)">
      ${blocks}
      <path d="M-80 286H760" fill="none" stroke="var(--map-avenue-edge)" stroke-width="37"/>
      <path d="M-80 286H760" fill="none" stroke="var(--map-avenue)" stroke-width="34"/>
      <path d="M-80 286H760" fill="none" stroke="var(--map-avenue-center)" stroke-width="5"/>
      <path d="M60 266v40M246 266v40M416 266v40M576 266v40" stroke="var(--map-avenue-crossing)" stroke-width="19"/>
      <path d="M32 261h9m38 0h42m76 0h32m42 0h23m60 0h34m54 0h26m36 0h42m57 0h42M-5 311h39m39 0h34m50 0h22m88 0h25m76 0h28m38 0h23m53 0h34m88 0h45" fill="none" stroke="var(--map-tree)" stroke-linecap="round" stroke-width="8" stroke-dasharray="1 14"/>
      <g font-size="16.5" fill="var(--map-road-name)" font-weight="500" stroke="var(--map-road)" stroke-width="4" paint-order="stroke">
        <text x="143" y="-15">R. dos Timbiras</text>
        <text x="515" y="115">R. Guajajaras</text>
        <text transform="translate(582 180) rotate(-90)">R. Araguari</text>
        <text transform="translate(66 194) rotate(-90)">R. Paracatu</text>
        <text x="67" y="292" font-size="18" fill="var(--map-avenue-name)" stroke="var(--map-avenue-name-halo)" stroke-width="6">${outside?'Av. A. de Lima':'Av. Augusto de Lima'}</text>
        <text x="485" y="420">R. dos Goitacazes</text>
      </g>
    </g>
    <circle cx="${cx}" cy="${cy}" r="${radius}" fill="var(--map-area)" fill-opacity=".115" stroke="var(--map-area-edge)" stroke-width="3.5" stroke-linecap="round" stroke-dasharray="9 9"/>
    ${failed?'':`<path d="M${cx} ${cy}L${px} ${py}" fill="none" stroke="${color}" stroke-width="4" stroke-dasharray="5 8" stroke-linecap="round"/>`}
    <g transform="translate(${cx} ${cy})">
      <ellipse rx="14" ry="5.5" fill="var(--map-venue-shade)" opacity=".18"/>
      <path ${shadow} d="M0 0C-6-8-33-29-33-48a33 33 0 1 1 66 0C33-29 6-8 0 0Z" fill="var(--map-venue)" stroke="var(--map-venue-edge)" stroke-width="4" stroke-linejoin="round"/>
      <path d="M-17-53L0-63 17-53ZM-12-47v12m8-12v12m8-12v12m8-12v12M-16-30h32" stroke="var(--map-venue-icon)" stroke-width="3.8" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
      <g ${shadow}>
        <rect x="${-venueWidth/2}" y="-135" width="${venueWidth}" height="43" rx="13" fill="var(--map-label-surface)"/>
        <text ${fit} y="-105" fill="var(--map-venue-name)" font-size="24" font-weight="700">${e(venue)}</text>
      </g>
      <g transform="translate(0 ${radius})"><rect x="-42" y="-17" width="84" height="34" rx="17" fill="var(--map-label-surface)" stroke="var(--map-radius-edge)" stroke-width="1.5"/>
        <text y="7" fill="var(--map-radius-name)" font-size="21" font-weight="700">${radiusMeters} m</text>
      </g>
    </g>
    ${failed?'':`<g transform="translate(${px} ${py})" fill="${color}">
      <circle r="29" fill-opacity=".2"/>
      <circle r="15" stroke="var(--map-user-edge)" stroke-width="5" ${shadow}/>
      <text y="56" font-size="23" font-weight="700" stroke="var(--map-user-halo)" stroke-width="7" stroke-linejoin="round" paint-order="stroke" fill="${ink}">Você · ${meters} m</text>
    </g>`}
  </svg>`;
}

// Vista orientada ao norte. Cada quadrícula mede meio raio do perímetro.
function locationDiagram({bearing,meters,status,radius}){
  const unavailable=status==='indisponível',color=status==='fora'?'var(--map-legend-outside)':'var(--map-user)';
  const r=88,ratio=Number(meters)/radius,d=r*Math.min(ratio,2);
  const angle=Number(bearing)||0;
  const x=330+d*Math.sin(angle),y=208-d*Math.cos(angle);
  return `<svg viewBox="0 0 660 416" xmlns="http://www.w3.org/2000/svg" font-family="Arial,sans-serif" text-anchor="middle">
    <defs><pattern id="agMesh" width="44" height="44" patternUnits="userSpaceOnUse" x="330" y="208"><rect width="44" height="44" fill="var(--map-grid)" stroke="var(--map-grid-line)" stroke-width="1.5"/></pattern></defs>
    <rect width="660" height="416" fill="url(#agMesh)"/>
    <circle cx="330" cy="208" r="176" fill="none" stroke="var(--map-grid-circle)" stroke-width="2"/>
    <circle cx="330" cy="208" r="${r}" fill="var(--map-grid-area)" stroke="var(--map-grid-area-edge)" stroke-dasharray="9 7" stroke-width="3"/>
    <path d="M606 35l-14 37 14-9 14 9Z" fill="var(--map-grid-label)"/><text x="606" y="103" font-size="22" font-weight="700" fill="var(--map-grid-label)">N</text>
    <path d="M32 370v12h88v-12" fill="none" stroke="var(--map-grid-label)" stroke-width="3"/>
    <text x="76" y="361" font-size="22" font-weight="700" fill="var(--map-grid-label)">${radius} m</text>
    ${unavailable?'':`<path d="M330 208L${x} ${y}" fill="none" stroke="${color}" stroke-width="4" stroke-dasharray="6 6"/>`}
    <circle cx="330" cy="208" r="22" fill="var(--map-venue)" stroke="var(--map-venue-edge)" stroke-width="4"/>
    <path transform="translate(330 208)" d="M-11-5L0-11 11-5ZM-8-1v7m8-7v7m8-7v7M-10 10h20" stroke="var(--map-venue-icon)" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
    ${unavailable?'':ratio>2?`<path d="M0 -21L-18 15 0 8 18 15Z" fill="${color}" stroke="var(--map-user-edge)" stroke-width="3" transform="translate(${x} ${y}) rotate(${angle*180/Math.PI})"/>`:
     `<circle cx="${x}" cy="${y}" r="24" fill="${color}" fill-opacity=".19"/><circle cx="${x}" cy="${y}" r="12" fill="${color}" stroke="var(--map-user-edge)" stroke-width="4"/>`}
    </svg>`;
}
