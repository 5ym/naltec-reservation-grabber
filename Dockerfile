FROM oven/bun:1.5 AS build
RUN apt-get update && apt-get install -y --no-install-recommends chromium-headless-shell tini
COPY index.ts .
# Chromium は、動くのに要るファイルだけを移す。libsoftokn3 と libfreeblpriv3 は HTTPS を開くときに読み込まれ、ldd には出ない
RUN bun build --compile --trim index.ts --outfile /out/app \
    && cd /usr/lib/chromium \
    && cp -rL --parents "$PWD"/chromium-headless-shell "$PWD"/*.pak "$PWD"/*.dat "$PWD"/*.bin /etc/fonts /usr/share/fonts /usr/bin/tini-static /out \
    && cp -L --parents $(ldd chromium-headless-shell /out/app /usr/lib/*/libsoftokn3.so /usr/lib/*/libfreeblpriv3.so | grep -o '/[^ :]*\.so[^ :]*' | sed 's#^/lib#/usr/lib#' | sort -u) /out

FROM gcr.io/distroless/static-debian13:nonroot
COPY --from=build /out /
ENV BUN_CHROME_PATH=/usr/lib/chromium/chromium-headless-shell LANG=ja_JP.UTF-8 RUNNING_IN_DOCKER=1
USER nonroot
# 終わった Chromium のプロセスを片付け、Ctrl+C で止まるようにする
ENTRYPOINT ["/usr/bin/tini-static", "/app"]
