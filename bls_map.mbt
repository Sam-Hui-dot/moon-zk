// Simplified SWU and isogeny parameters from the EIP-2537 mapping document
// and RFC 9380, appendices E.2, E.3 and sections 8.8.1, 8.8.2.
// The coefficients below are stored in Montgomery form, constant term first.

///|
let bls_map_g1_a : BlsFp = BlsFp::from_montgomery({
  l0: 0x2f65aa0e9af5aa51UL,
  l1: 0x86464c2d1e8416c3UL,
  l2: 0xb85ce591b7bd31e2UL,
  l3: 0x27e11c91b5f24e7cUL,
  l4: 0x28376eda6bfc1835UL,
  l5: 0x155455c3e5071d85UL,
})

///|
let bls_map_g1_b : BlsFp = BlsFp::from_montgomery({
  l0: 0xfb996971fe22a1e0UL,
  l1: 0x9aa93eb35b742d6fUL,
  l2: 0x8c476013de99c5c4UL,
  l3: 0x873e27c3a221e571UL,
  l4: 0xca72b5e45a52d888UL,
  l5: 0x06824061418a386bUL,
})

///|
let bls_map_g1_z : BlsFp = BlsFp::from_montgomery({
  l0: 0x886c00000023ffdcUL,
  l1: 0x0f70008d3090001dUL,
  l2: 0x77672417ed5828c3UL,
  l3: 0x9dac23e943dc1740UL,
  l4: 0x50553f1b9c131521UL,
  l5: 0x078c712fbe0ab6e8UL,
})

///|
let bls_map_g1_x_num : FixedArray[BlsFp] = [
  BlsFp::from_montgomery({
    l0: 0x4d18b6f3af00131cUL,
    l1: 0x19fa219793fee28cUL,
    l2: 0x3f2885f1467f19aeUL,
    l3: 0x23dcea34f2ffb304UL,
    l4: 0xd15b58d2ffc00054UL,
    l5: 0x0913be200a20bef4UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x898985385cdbbd8bUL,
    l1: 0x3c79e43cc7d966aaUL,
    l2: 0x1597e193f4cd233aUL,
    l3: 0x8637ef1e4d6623adUL,
    l4: 0x11b22deed20d827bUL,
    l5: 0x07097bc5998784adUL,
  }),
  BlsFp::from_montgomery({
    l0: 0xa542583a480b664bUL,
    l1: 0xfc7169c026e568c6UL,
    l2: 0x5ba2ef314ed8b5a6UL,
    l3: 0x5b5491c05102f0e7UL,
    l4: 0xdf6e99707d2a0079UL,
    l5: 0x0784151ed7605524UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x494e212870f72741UL,
    l1: 0xab9be52fbda43021UL,
    l2: 0x26f5577994e34c3dUL,
    l3: 0x049dfee82aefbd60UL,
    l4: 0x65dadd7828505289UL,
    l5: 0x0e93d431ea011aebUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x90ee774bd6a74d45UL,
    l1: 0x7ada1c8a41bfb185UL,
    l2: 0x0f1a8953b325f464UL,
    l3: 0x104c24211be4805cUL,
    l4: 0x169139d319ea7a8fUL,
    l5: 0x09f20ead8e532bf6UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x6ddd93e2f43626b7UL,
    l1: 0xa5482c9aa1ccd7bdUL,
    l2: 0x143245631883f4bdUL,
    l3: 0x2e0a94ccf77ec0dbUL,
    l4: 0xb0282d480e56489fUL,
    l5: 0x18f4bfcbb4368929UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x23c5f0c953402dfdUL,
    l1: 0x7a43ff6958ce4fe9UL,
    l2: 0x2c390d3d2da5df63UL,
    l3: 0xd0df5c98e1f9d70fUL,
    l4: 0xffd89869a572b297UL,
    l5: 0x1277ffc72f25e8feUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x79f4f0490f06a8a6UL,
    l1: 0x85f894a88030fd81UL,
    l2: 0x12da3054b18b6410UL,
    l3: 0xe2a57f6505880d65UL,
    l4: 0xbba074f260e400f1UL,
    l5: 0x08b76279f621d028UL,
  }),
  BlsFp::from_montgomery({
    l0: 0xe67245ba78d5b00bUL,
    l1: 0x8456ba9a1f186475UL,
    l2: 0x7888bff6e6b33bb4UL,
    l3: 0xe21585b9a30f86cbUL,
    l4: 0x05a69cdcef55feeeUL,
    l5: 0x09e699dd9adfa5acUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x0de5c357bff57107UL,
    l1: 0x0a0db4ae6b1a10b2UL,
    l2: 0xe256bb67b3b3cd8dUL,
    l3: 0x8ad456574e9db24fUL,
    l4: 0x0443915f50fd4179UL,
    l5: 0x098c4bf7de8b6375UL,
  }),
  BlsFp::from_montgomery({
    l0: 0xe6b0617e7dd929c7UL,
    l1: 0xfe6e37d442537375UL,
    l2: 0x1dafdeda137a489eUL,
    l3: 0xe4efd1ad3f767cebUL,
    l4: 0x4a51d8667f0fe1cfUL,
    l5: 0x054fdf4bbf1d821cUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x72db2a50658d767bUL,
    l1: 0x8abf91faa257b3d5UL,
    l2: 0xe969d6833764ab47UL,
    l3: 0x464170142a1009ebUL,
    l4: 0xb14f01aadb30be2fUL,
    l5: 0x18ae6a856f40715dUL,
  }),
]

///|
let bls_map_g1_x_den : FixedArray[BlsFp] = [
  BlsFp::from_montgomery({
    l0: 0xb962a077fdb0f945UL,
    l1: 0xa6a9740fefda13a0UL,
    l2: 0xc14d568c3ed6c544UL,
    l3: 0xb43fc37b908b133eUL,
    l4: 0x9c0b3ac929599016UL,
    l5: 0x0165aa6c93ad115fUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x23279a3ba506c1d9UL,
    l1: 0x92cfca0a9465176aUL,
    l2: 0x3b294ab13755f0ffUL,
    l3: 0x116dda1c5070ae93UL,
    l4: 0xed4530924cec2045UL,
    l5: 0x083383d6ed81f1ceUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x9885c2a6449fecfcUL,
    l1: 0x4a2b54ccd37733f0UL,
    l2: 0x17da9ffd8738c142UL,
    l3: 0xa0fba72732b3fafdUL,
    l4: 0xff364f36e54b6812UL,
    l5: 0x0f29c13c660523e2UL,
  }),
  BlsFp::from_montgomery({
    l0: 0xe349cc118278f041UL,
    l1: 0xd487228f2f3204fbUL,
    l2: 0xc9d325849ade5150UL,
    l3: 0x43a92bd69c15c2dfUL,
    l4: 0x1c2c7844bc417be4UL,
    l5: 0x12025184f407440cUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x587f65ae6acb057bUL,
    l1: 0x1444ef325140201fUL,
    l2: 0xfbf995e71270da49UL,
    l3: 0xccda066072436a42UL,
    l4: 0x7408904f0f186bb2UL,
    l5: 0x13b93c63edf6c015UL,
  }),
  BlsFp::from_montgomery({
    l0: 0xfb918622cd141920UL,
    l1: 0x4a4c64423ecaddb4UL,
    l2: 0x0beb232927f7fb26UL,
    l3: 0x30f94df6f83a3dc2UL,
    l4: 0xaeedd424d780f388UL,
    l5: 0x06cc402dd594bbebUL,
  }),
  BlsFp::from_montgomery({
    l0: 0xd41f761151b23f8fUL,
    l1: 0x32a92465435719b3UL,
    l2: 0x64f436e888c62cb9UL,
    l3: 0xdf70a9a1f757c6e4UL,
    l4: 0x6933a38d5b594c81UL,
    l5: 0x0c6f7f7237b46606UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x693c08747876c8f7UL,
    l1: 0x22c9850bf9cf80f0UL,
    l2: 0x8e9071dab950c124UL,
    l3: 0x89bc62d61c7baf23UL,
    l4: 0xbc6be2d8dad57c23UL,
    l5: 0x17916987aa14a122UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x1be3ff439c1316fdUL,
    l1: 0x9965243a7571dfa7UL,
    l2: 0xc7f7f62962f5cd81UL,
    l3: 0x32c6aa9af394361cUL,
    l4: 0xbbc2ee18e1c227f4UL,
    l5: 0x0c102cbac531bb34UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x997614c97bacbf07UL,
    l1: 0x61f86372b99192c0UL,
    l2: 0x5b8c95fc14353fc3UL,
    l3: 0xca2b066c2a87492fUL,
    l4: 0x16178f5bbf698711UL,
    l5: 0x12a6dcd7f0f4e0e8UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x760900000002fffdUL,
    l1: 0xebf4000bc40c0002UL,
    l2: 0x5f48985753c758baUL,
    l3: 0x77ce585370525745UL,
    l4: 0x5c071a97a256ec6dUL,
    l5: 0x15f65ec3fa80e493UL,
  }),
]

///|
let bls_map_g1_y_num : FixedArray[BlsFp] = [
  BlsFp::from_montgomery({
    l0: 0x2b567ff3e2837267UL,
    l1: 0x1d4d9e57b958a767UL,
    l2: 0xce028fea04bd7373UL,
    l3: 0xcc31a30a0b6cd3dfUL,
    l4: 0x7d7b18a682692693UL,
    l5: 0x0d300744d42a0310UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x99c2555fa542493fUL,
    l1: 0xfe7f53cc4874f878UL,
    l2: 0x5df0608b8f97608aUL,
    l3: 0x14e03832052b49c8UL,
    l4: 0x706326a6957dd5a4UL,
    l5: 0x0a8dadd9c2414555UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x13d942922a5cf63aUL,
    l1: 0x357e33e36e261e7dUL,
    l2: 0xcf05a27c8456088dUL,
    l3: 0x0000bd1de7ba50f0UL,
    l4: 0x83d0c7532f8c1fdeUL,
    l5: 0x13f70bf38bbf2905UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x5c57fd95bfafbdbbUL,
    l1: 0x28a359a65e541707UL,
    l2: 0x3983ceb4f6360b6dUL,
    l3: 0xafe19ff6f97e6d53UL,
    l4: 0xb3468f4550192bf7UL,
    l5: 0x0bb6cde49d8ba257UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x590b62c7ff8a513fUL,
    l1: 0x314b4ce372cacefdUL,
    l2: 0x6bef32ce94b8a800UL,
    l3: 0x6ddf84a095713d5fUL,
    l4: 0x64eace4cb0982191UL,
    l5: 0x0386213c651b888dUL,
  }),
  BlsFp::from_montgomery({
    l0: 0xa5310a31111bbcddUL,
    l1: 0xa14ac0f5da148982UL,
    l2: 0xf9ad9cc95423d2e9UL,
    l3: 0xaa6ec095283ee4a7UL,
    l4: 0xcf5b1f022e1c9107UL,
    l5: 0x01fddf5aed881793UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x65a572b0d7a7d950UL,
    l1: 0xe25c2d8183473a19UL,
    l2: 0xc2fcebe7cb877dbdUL,
    l3: 0x05b2d36c769a89b0UL,
    l4: 0xba12961be86e9efbUL,
    l5: 0x07eb1b29c1dfde1fUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x93e09572f7c4cd24UL,
    l1: 0x364e929076795091UL,
    l2: 0x8569467e68af51b5UL,
    l3: 0xa47da89439f5340fUL,
    l4: 0xf4fa918082e44d64UL,
    l5: 0x0ad52ba3e6695a79UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x911429844e0d5f54UL,
    l1: 0xd03f51a3516bb233UL,
    l2: 0x3d587e5640536e66UL,
    l3: 0xfa86d2a3a9a73482UL,
    l4: 0xa90ed5adf1ed5537UL,
    l5: 0x149c9c326a5e7393UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x462bbeb03c12921aUL,
    l1: 0xdc9af5fa0a274a17UL,
    l2: 0x9a558ebde836ebedUL,
    l3: 0x649ef8f11a4fae46UL,
    l4: 0x8100e1652b3cdc62UL,
    l5: 0x1862bd62c291dacbUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x05c9b8ca89f12c26UL,
    l1: 0x0194160fa9b9ac4fUL,
    l2: 0x6a643d5a6879fa2cUL,
    l3: 0x14665bdd8846e19dUL,
    l4: 0xbb1d0d53af3ff6bfUL,
    l5: 0x12c7e1c3b28962e5UL,
  }),
  BlsFp::from_montgomery({
    l0: 0xb55ebf900b8a3e17UL,
    l1: 0xfedc77ec1a9201c4UL,
    l2: 0x1f07db10ea1a4df4UL,
    l3: 0x0dfbd15dc41a594dUL,
    l4: 0x389547f2334a5391UL,
    l5: 0x02419f98165871a4UL,
  }),
  BlsFp::from_montgomery({
    l0: 0xb416af000745fc20UL,
    l1: 0x8e563e9d1ea6d0f5UL,
    l2: 0x7c763e17763a0652UL,
    l3: 0x01458ef0159ebbefUL,
    l4: 0x8346fe421f96bb13UL,
    l5: 0x0d2d7b829ce324d2UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x93096bb538d64615UL,
    l1: 0x6f2a2619951d823aUL,
    l2: 0x8f66b3ea59514fa4UL,
    l3: 0xf563e63704f7092fUL,
    l4: 0x724b136c4cf2d9faUL,
    l5: 0x046959cfcfd0bf49UL,
  }),
  BlsFp::from_montgomery({
    l0: 0xea748d4b6e405346UL,
    l1: 0x91e9079c2c02d58fUL,
    l2: 0x41064965946d9b59UL,
    l3: 0xa06731f1d2bbe1eeUL,
    l4: 0x07f897e267a33f1bUL,
    l5: 0x1017290919210e5fUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x872aa6c17d985097UL,
    l1: 0xeecc53161264562aUL,
    l2: 0x07afe37afff55002UL,
    l3: 0x54759078e5be6838UL,
    l4: 0xc4b92d15db8acca8UL,
    l5: 0x106d87d1b51d13b9UL,
  }),
]

///|
let bls_map_g1_y_den : FixedArray[BlsFp] = [
  BlsFp::from_montgomery({
    l0: 0xeb6c359d47e52b1cUL,
    l1: 0x18ef5f8a10634d60UL,
    l2: 0xddfa71a0889d5b7eUL,
    l3: 0x723e71dcc5fc1323UL,
    l4: 0x52f45700b70d5c69UL,
    l5: 0x0a8b981ee47691f1UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x616a3c4f5535b9fbUL,
    l1: 0x6f5f037395dbd911UL,
    l2: 0xf25f4cc5e35c65daUL,
    l3: 0x3e50dffea3c62658UL,
    l4: 0x6a33dca523560776UL,
    l5: 0x0fadeff77b6bfe3eUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x2be9b66df470059cUL,
    l1: 0x24a2c159a3d36742UL,
    l2: 0x115dbe7ad10c2a37UL,
    l3: 0xb6634a652ee5884dUL,
    l4: 0x04fe8bb2b8d81af4UL,
    l5: 0x01c2a7a256fe9c41UL,
  }),
  BlsFp::from_montgomery({
    l0: 0xf27bf8ef3b75a386UL,
    l1: 0x898b367476c9073fUL,
    l2: 0x24482e6b8c2f4e5fUL,
    l3: 0xc8e0bbd6fe110806UL,
    l4: 0x59b0c17f7631448aUL,
    l5: 0x11037cd58b3dbfbdUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x31c7912ea267eec6UL,
    l1: 0x1dbf6f1c5fcdb700UL,
    l2: 0xd30d4fe3ba86fdb1UL,
    l3: 0x3cae528fbee9a2a4UL,
    l4: 0xb1cce69b6aa9ad9aUL,
    l5: 0x044393bb632d94fbUL,
  }),
  BlsFp::from_montgomery({
    l0: 0xc66ef6efeeb5c7e8UL,
    l1: 0x9824c289dd72bb55UL,
    l2: 0x71b1a4d2f119981dUL,
    l3: 0x104fc1aafb0919ccUL,
    l4: 0x0e49df01d942a628UL,
    l5: 0x096c3a09773272d4UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x9abc11eb5fadeff4UL,
    l1: 0x32dca50a885728f0UL,
    l2: 0xfb1fa3721569734cUL,
    l3: 0xc4b76271ea6506b3UL,
    l4: 0xd466a75599ce728eUL,
    l5: 0x0c81d4645f4cb6edUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x4199f10e5b8be45bUL,
    l1: 0xda64e495b1e87930UL,
    l2: 0xcb353efe9b33e4ffUL,
    l3: 0x9e9efb24aa6424c6UL,
    l4: 0xf08d33680a237465UL,
    l5: 0x0d3378023e4c7406UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x7eb4ae92ec74d3a5UL,
    l1: 0xc341b4aa9fac3497UL,
    l2: 0x5be603899e907687UL,
    l3: 0x03bfd9cca75cbdebUL,
    l4: 0x564c2935a96bfa93UL,
    l5: 0x0ef3c33371e2fdb5UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x7ee91fd449f6ac2eUL,
    l1: 0xe5d5bd5cb9357a30UL,
    l2: 0x773a8ca5196b1380UL,
    l3: 0xd0fda172174ed023UL,
    l4: 0x6cb95e0fa776aeadUL,
    l5: 0x0d22d5a40cec7cffUL,
  }),
  BlsFp::from_montgomery({
    l0: 0xf727e09285fd8519UL,
    l1: 0xdc9d55a83017897bUL,
    l2: 0x7549d8bd057894aeUL,
    l3: 0x178419613d90d8f8UL,
    l4: 0xfce95ebdeb5b490aUL,
    l5: 0x0467ffaef23fc49eUL,
  }),
  BlsFp::from_montgomery({
    l0: 0xc1769e6a7c385f1bUL,
    l1: 0x79bc930deac01c03UL,
    l2: 0x5461c75a23ede3b5UL,
    l3: 0x6e20829e5c230c45UL,
    l4: 0x828e0f1e772a53cdUL,
    l5: 0x116aefa749127bffUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x101c10bf2744c10aUL,
    l1: 0xbbf18d053a6a3154UL,
    l2: 0xa0ecf39ef026f602UL,
    l3: 0xfc009d4996dc5153UL,
    l4: 0xb9000209d5bd08d3UL,
    l5: 0x189e5fe4470cd73cUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x7ebd546ca1575ed2UL,
    l1: 0xe47d5a981d081b55UL,
    l2: 0x57b2b625b6d4ca21UL,
    l3: 0xb0a1ba04228520ccUL,
    l4: 0x98738983c2107ff3UL,
    l5: 0x13dddbc4799d81d6UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x09319f2e39834935UL,
    l1: 0x039e952cbdb05c21UL,
    l2: 0x55ba77a9a2f76493UL,
    l3: 0xfd04e3dfc6086467UL,
    l4: 0xfb95832e7d78742eUL,
    l5: 0x0ef9c24eccaf5e0eUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x760900000002fffdUL,
    l1: 0xebf4000bc40c0002UL,
    l2: 0x5f48985753c758baUL,
    l3: 0x77ce585370525745UL,
    l4: 0x5c071a97a256ec6dUL,
    l5: 0x15f65ec3fa80e493UL,
  }),
]

///|
fn bls_map_g1_eval(coeffs : FixedArray[BlsFp], x : BlsFp) -> BlsFp {
  let mut value = BlsFp::zero()
  for i = coeffs.length() - 1; i >= 0; i = i - 1 {
    value = value.mul(x).add(coeffs[i])
  }
  value
}

///|
/// Map one field element with RFC 9380 Simplified SWU, the 11-isogeny,
/// and effective cofactor clearing as specified by EIP-2537.
pub fn bls_map_g1(u : BlsFp) -> BlsG1 {
  let a = bls_map_g1_a
  let b = bls_map_g1_b
  let z = bls_map_g1_z
  let zu2 = z.mul(u.square())
  let denominator = zu2.square().add(zu2)
  let mut x = match denominator.mul(a).inv() {
    Some(inv) => b.neg().mul(denominator.add(BlsFp::one())).mul(inv)
    None => b.mul(z.mul(a).inv().unwrap())
  }
  let y = match x.square().mul(x).add(a.mul(x)).add(b).sqrt() {
    Some(y) => y
    None => {
      x = x.mul(zu2)
      x.square().mul(x).add(a.mul(x)).add(b).sqrt().unwrap()
    }
  }
  let y = if y.sgn0() == u.sgn0() { y } else { y.neg() }
  guard bls_map_g1_eval(bls_map_g1_x_den, x).inv() is Some(x_inv) &&
    bls_map_g1_eval(bls_map_g1_y_den, x).inv() is Some(y_inv) else {
    return BlsG1::identity()
  }
  let point : BlsG1 = {
    x: bls_map_g1_eval(bls_map_g1_x_num, x).mul(x_inv),
    y: y.mul(bls_map_g1_eval(bls_map_g1_y_num, x)).mul(y_inv),
    infinity: false,
  }
  let point = point.to_projective()
  point.scalar_mul_u256(U256::from_u64(bls_seed_abs + 1UL)).to_affine()
}

///|
let bls_map_g2_a : BlsFp2 = BlsFp2::new(
  BlsFp::from_montgomery({
    l0: 0x0000000000000000UL,
    l1: 0x0000000000000000UL,
    l2: 0x0000000000000000UL,
    l3: 0x0000000000000000UL,
    l4: 0x0000000000000000UL,
    l5: 0x0000000000000000UL,
  }),
  BlsFp::from_montgomery({
    l0: 0xe53a000003135242UL,
    l1: 0x01080c0fdef80285UL,
    l2: 0xe7889edbe340f6bdUL,
    l3: 0x0b51375126310601UL,
    l4: 0x02d6985717c744abUL,
    l5: 0x1220b4e979ea5467UL,
  }),
)

///|
let bls_map_g2_b : BlsFp2 = BlsFp2::new(
  BlsFp::from_montgomery({
    l0: 0x22ea00000cf89db2UL,
    l1: 0x6ec832df71380aa4UL,
    l2: 0x6e1b94403db5a66eUL,
    l3: 0x75bf3c53a79473baUL,
    l4: 0x3dd3a569412c0a34UL,
    l5: 0x125cdb5e74dc4fd1UL,
  }),
  BlsFp::from_montgomery({
    l0: 0x22ea00000cf89db2UL,
    l1: 0x6ec832df71380aa4UL,
    l2: 0x6e1b94403db5a66eUL,
    l3: 0x75bf3c53a79473baUL,
    l4: 0x3dd3a569412c0a34UL,
    l5: 0x125cdb5e74dc4fd1UL,
  }),
)

///|
let bls_map_g2_z : BlsFp2 = BlsFp2::new(
  BlsFp::from_montgomery({
    l0: 0x87ebfffffff9555cUL,
    l1: 0x656fffe5da8ffffaUL,
    l2: 0x0fd0749345d33ad2UL,
    l3: 0xd951e663066576f4UL,
    l4: 0xde291a3d41e980d3UL,
    l5: 0x0815664c7dfe040dUL,
  }),
  BlsFp::from_montgomery({
    l0: 0x43f5fffffffcaaaeUL,
    l1: 0x32b7fff2ed47fffdUL,
    l2: 0x07e83a49a2e99d69UL,
    l3: 0xeca8f3318332bb7aUL,
    l4: 0xef148d1ea0f4c069UL,
    l5: 0x040ab3263eff0206UL,
  }),
)

///|
let bls_map_g2_x_num : FixedArray[BlsFp2] = [
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x47f671c71ce05e62UL,
      l1: 0x06dd57071206393eUL,
      l2: 0x7c80cd2af3fd71a2UL,
      l3: 0x048103ea9e6cd062UL,
      l4: 0xc54516acc8d037f6UL,
      l5: 0x13808f550920ea41UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x47f671c71ce05e62UL,
      l1: 0x06dd57071206393eUL,
      l2: 0x7c80cd2af3fd71a2UL,
      l3: 0x048103ea9e6cd062UL,
      l4: 0xc54516acc8d037f6UL,
      l5: 0x13808f550920ea41UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x5fe55555554c71d0UL,
      l1: 0x873fffdd236aaaa3UL,
      l2: 0x6a6b4619b26ef918UL,
      l3: 0x21c2888408874945UL,
      l4: 0x2836cda7028cabc5UL,
      l5: 0x0ac73310a7fd5abdUL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x0a0c5555555971c3UL,
      l1: 0xdb0c00101f9eaaaeUL,
      l2: 0xb1fb2f941d797997UL,
      l3: 0xd3960742ef416e1cUL,
      l4: 0xb70040e2c20556f4UL,
      l5: 0x149d7861e581393bUL,
    }),
    BlsFp::from_montgomery({
      l0: 0xaff2aaaaaaa638e8UL,
      l1: 0x439fffee91b55551UL,
      l2: 0xb535a30cd9377c8cUL,
      l3: 0x90e144420443a4a2UL,
      l4: 0x941b66d3814655e2UL,
      l5: 0x0563998853fead5eUL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x40aac71c71c725edUL,
      l1: 0x190955557a84e38eUL,
      l2: 0xd817050a8f41abc3UL,
      l3: 0xd86485d4c87f6fb1UL,
      l4: 0x696eb479f885d059UL,
      l5: 0x198e1a74328002d2UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
  ),
]

///|
let bls_map_g2_x_den : FixedArray[BlsFp2] = [
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x1f3affffff13ab97UL,
      l1: 0xf25bfc611da3ff3eUL,
      l2: 0xca3757cb3819b208UL,
      l3: 0x3e6427366f8cec18UL,
      l4: 0x03977bc86095b089UL,
      l5: 0x04f69db13f39a952UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x447600000027552eUL,
      l1: 0xdcb8009a43480020UL,
      l2: 0x6f7ee9ce4a6e8b59UL,
      l3: 0xb10330b7c0a95bc6UL,
      l4: 0x6140b1fcfb1e54b7UL,
      l5: 0x0381be097f0bb4e1UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x7588ffffffd8557dUL,
      l1: 0x41f3ff646e0bffdfUL,
      l2: 0xf7b1e8d2ac426acaUL,
      l3: 0xb3741acd32dbb6f8UL,
      l4: 0xe9daf5b9482d581fUL,
      l5: 0x167f53e0ba7431b8UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x760900000002fffdUL,
      l1: 0xebf4000bc40c0002UL,
      l2: 0x5f48985753c758baUL,
      l3: 0x77ce585370525745UL,
      l4: 0x5c071a97a256ec6dUL,
      l5: 0x15f65ec3fa80e493UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
  ),
]

///|
let bls_map_g2_y_num : FixedArray[BlsFp2] = [
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x96d8f684bdfc77beUL,
      l1: 0xb530e4f43b66d0e2UL,
      l2: 0x184a88ff379652fdUL,
      l3: 0x57cb23ecfae804e1UL,
      l4: 0x0fd2e39eada3eba9UL,
      l5: 0x08c8055e31c5d5c3UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x96d8f684bdfc77beUL,
      l1: 0xb530e4f43b66d0e2UL,
      l2: 0x184a88ff379652fdUL,
      l3: 0x57cb23ecfae804e1UL,
      l4: 0x0fd2e39eada3eba9UL,
      l5: 0x08c8055e31c5d5c3UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
    BlsFp::from_montgomery({
      l0: 0xbf0a71c71c91b406UL,
      l1: 0x4d6d55d28b7638fdUL,
      l2: 0x9d82f98e5f205aeeUL,
      l3: 0xa27aa27b1d1a18d5UL,
      l4: 0x02c3b2b2d2938e86UL,
      l5: 0x0c7d13420b09807fUL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0xd7f9555555531c74UL,
      l1: 0x21cffff748daaaa8UL,
      l2: 0x5a9ad1866c9bbe46UL,
      l3: 0x4870a2210221d251UL,
      l4: 0x4a0db369c0a32af1UL,
      l5: 0x02b1ccc429ff56afUL,
    }),
    BlsFp::from_montgomery({
      l0: 0xe205aaaaaaac8e37UL,
      l1: 0xfcdc000768795556UL,
      l2: 0x0c96011a8a1537ddUL,
      l3: 0x1c06a963f163406eUL,
      l4: 0x010df44c82a881e6UL,
      l5: 0x174f45260f808febUL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0xa470bda12f67f35cUL,
      l1: 0xc0fe38e23327b425UL,
      l2: 0xc9d3d0f2c6f0678dUL,
      l3: 0x1c55c9935b5a982eUL,
      l4: 0x27f6c0e2f0746764UL,
      l5: 0x117c5e6e28aa9054UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
  ),
]

///|
let bls_map_g2_y_den : FixedArray[BlsFp2] = [
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x0162fffffa765adfUL,
      l1: 0x8f7bea480083fb75UL,
      l2: 0x561b3c2259e93611UL,
      l3: 0x11e19fc1a9c875d5UL,
      l4: 0xca713efc00367660UL,
      l5: 0x03c6a03d41da1151UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x0162fffffa765adfUL,
      l1: 0x8f7bea480083fb75UL,
      l2: 0x561b3c2259e93611UL,
      l3: 0x11e19fc1a9c875d5UL,
      l4: 0xca713efc00367660UL,
      l5: 0x03c6a03d41da1151UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x5db0fffffd3b02c5UL,
      l1: 0xd713f52358ebfdbaUL,
      l2: 0x5ea60761a84d161aUL,
      l3: 0xbb2c75a34ea6c44aUL,
      l4: 0x0ac6735921c1119bUL,
      l5: 0x0ee3d913bdacfbf6UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x66b10000003affc5UL,
      l1: 0xcb1400e764ec0030UL,
      l2: 0xa73e5eb56fa5d106UL,
      l3: 0x8984c913a0fe09a9UL,
      l4: 0x11e10afb78ad7f13UL,
      l5: 0x05429d0e3e918f52UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x534dffffffc4aae6UL,
      l1: 0x5397ff174c67ffcfUL,
      l2: 0xbff273eb870b251dUL,
      l3: 0xdaf2827152870915UL,
      l4: 0x393a9cbaca9e2dc3UL,
      l5: 0x14be74dbfaee5748UL,
    }),
  ),
  BlsFp2::new(
    BlsFp::from_montgomery({
      l0: 0x760900000002fffdUL,
      l1: 0xebf4000bc40c0002UL,
      l2: 0x5f48985753c758baUL,
      l3: 0x77ce585370525745UL,
      l4: 0x5c071a97a256ec6dUL,
      l5: 0x15f65ec3fa80e493UL,
    }),
    BlsFp::from_montgomery({
      l0: 0x0000000000000000UL,
      l1: 0x0000000000000000UL,
      l2: 0x0000000000000000UL,
      l3: 0x0000000000000000UL,
      l4: 0x0000000000000000UL,
      l5: 0x0000000000000000UL,
    }),
  ),
]

///|
fn bls_map_g2_eval(coeffs : FixedArray[BlsFp2], x : BlsFp2) -> BlsFp2 {
  let mut value = BlsFp2::zero()
  for i = coeffs.length() - 1; i >= 0; i = i - 1 {
    value = value.mul(x).add(coeffs[i])
  }
  value
}

///|
/// Map one field element with RFC 9380 Simplified SWU, the 3-isogeny,
/// and effective cofactor clearing as specified by EIP-2537.
pub fn bls_map_g2(u : BlsFp2) -> BlsG2 {
  let a = bls_map_g2_a
  let b = bls_map_g2_b
  let z = bls_map_g2_z
  let zu2 = z.mul(u.square())
  let denominator = zu2.square().add(zu2)
  let mut x = match denominator.mul(a).inv() {
    Some(inv) => b.neg().mul(denominator.add(BlsFp2::one())).mul(inv)
    None => b.mul(z.mul(a).inv().unwrap())
  }
  let y = match x.square().mul(x).add(a.mul(x)).add(b).sqrt() {
    Some(y) => y
    None => {
      x = x.mul(zu2)
      x.square().mul(x).add(a.mul(x)).add(b).sqrt().unwrap()
    }
  }
  let y = if y.sgn0() == u.sgn0() { y } else { y.neg() }
  guard bls_map_g2_eval(bls_map_g2_x_den, x).inv() is Some(x_inv) &&
    bls_map_g2_eval(bls_map_g2_y_den, x).inv() is Some(y_inv) else {
    return BlsG2::identity()
  }
  let point : BlsG2 = {
    x: bls_map_g2_eval(bls_map_g2_x_num, x).mul(x_inv),
    y: y.mul(bls_map_g2_eval(bls_map_g2_y_num, x)).mul(y_inv),
    infinity: false,
  }
  let point = point.to_projective()
  // RFC 9380 G.3, using the negative seed and twist Frobenius.
  let t1 = point.mul_seed()
  let t2 = point.psi()
  let t3 = point.double().psi().psi().sub(t2)
  t3.add(t1.add(t2).mul_seed()).sub(t1).sub(point).to_affine()
}
