import {defineConfig} from 'vite';
export default defineConfig({server:{host:true,port:5173,watch:{usePolling:process.env.VITE_USE_POLLING==='true'},proxy:{'/api':process.env.VITE_API_PROXY||'http://localhost:3000'}}});
