import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
const script = fileURLToPath(new URL('create_seed.py',import.meta.url));
const result = spawnSync(process.env.PYTHON || 'python',['-B','-X','utf8',script,...process.argv.slice(2)],{stdio:'inherit'});
if(result.error) throw result.error;
process.exitCode = result.status;
