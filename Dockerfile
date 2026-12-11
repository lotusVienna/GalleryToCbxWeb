FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY GalleryToCbxWeb.csproj ./
RUN dotnet restore
COPY Program.cs ./
COPY wwwroot ./wwwroot
RUN dotnet publish -c Release -o /publish --no-restore

FROM mcr.microsoft.com/playwright/dotnet:v1.49.0-noble
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /publish ./
ENV DATA_DIR=/staging CONFIG_DIR=/config PORT=8781
RUN mkdir -p /staging /config && useradd --system --uid 10002 --create-home gtb \
    && chown -R 10002:10002 /app /staging /config
USER 10002:10002
EXPOSE 8781
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD curl -fsS http://127.0.0.1:8781/health || exit 1
ENTRYPOINT ["dotnet", "GalleryToCbxWeb.dll"]
