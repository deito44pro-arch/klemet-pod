# Machine de rendu des vidéos Klemet sur carte louée (Runpod) : tout est déjà installé,
# la pod démarre prête. Le moteur et l'histoire sont envoyés à chaque commande par outils/pod.mjs.
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive NVIDIA_VISIBLE_DEVICES=all NVIDIA_DRIVER_CAPABILITIES=all
# outils de base, ffmpeg (x264), Vulkan (Chrome dessine avec la carte graphique par Vulkan)
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl xz-utils ffmpeg libvulkan1 \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /usr/share/vulkan/icd.d \
 && printf '{"file_format_version":"1.0.0","ICD":{"library_path":"libGLX_nvidia.so.0","api_version":"1.3"}}' > /usr/share/vulkan/icd.d/nvidia_icd.json
# Node
RUN curl -fsSL https://nodejs.org/dist/v22.12.0/node-v22.12.0-linux-x64.tar.xz | tar -xJ -C /opt
ENV PATH=/opt/node-v22.12.0-linux-x64/bin:$PATH
# three.js, Playwright et Google Chrome (encode le H.264 et dessine en Vulkan ; Chromium ne sait pas)
WORKDIR /k/moteur
RUN printf '%s' '{"name":"m","private":true,"type":"module","dependencies":{"three":"0.187.0","postprocessing":"6.39.6","n8ao":"2.1.0","playwright":"1.65.2"}}' > package.json \
 && npm i && npx playwright install --with-deps chrome && rm -rf /var/lib/apt/lists/* /root/.npm
# runpodctl : renvoie la vidéo finie au Mac
RUN curl -fsSL -o /usr/local/bin/runpodctl https://github.com/runpod/runpodctl/releases/download/v3.1.1/runpodctl-linux-amd64 \
 && chmod +x /usr/local/bin/runpodctl && touch /k/pret
WORKDIR /k
CMD ["sleep", "infinity"]
