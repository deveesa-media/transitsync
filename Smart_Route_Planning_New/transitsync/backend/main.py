"""FastAPI application exposing TransitSync's Backend Smart Route Planning API."""

from __future__ import annotations

import os
from contextlib import asynccontextmanager
from pathlib import Path
from typing import Optional

from fastapi import FastAPI, HTTPException, Query
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles

from transitsync.backend.schemas import HealthResponse, SearchRequest, SearchResponse
from transitsync.backend.forecasts import ForecastStore, router as forecast_router
from transitsync.data_pipeline.multimodal_catalog import MultiModalCatalogBuilder
from transitsync.data_pipeline.providers import (
    BRTProvider,
    ENRProvider,
    GTFSProvider,
    MonorailProvider,
)
from transitsync.data_pipeline.schedule_manager import ServiceDateError
from transitsync.route_planning_service import LocationNotFoundError, RoutePlanningService
from transitsync.utils.geo_utils import find_nearby_stops

DEFAULT_DATA_DIR = Path(__file__).resolve().parents[2] / "data"
DEFAULT_GTFS_DIR = DEFAULT_DATA_DIR / "raw"
FRONTEND_DIR = Path(__file__).resolve().parents[1] / "frontend"


def _build_multimodal_service(
    gtfs_dir: Path,
    data_dir: Path,
) -> RoutePlanningService:
    providers = [GTFSProvider(gtfs_dir, align_out_of_range_dates=True)]
    if (data_dir / "rail").exists():
        providers.append(ENRProvider(data_dir / "rail"))
    if (data_dir / "monorail").exists():
        providers.append(MonorailProvider(data_dir / "monorail"))
    if (data_dir / "brt").exists():
        providers.append(BRTProvider(data_dir / "brt"))

    interchanges_path = data_dir / "interchanges" / "transfers.csv"
    builder = MultiModalCatalogBuilder(
        providers=providers,
        interchanges_path=interchanges_path if interchanges_path.exists() else None,
    )
    return RoutePlanningService.from_multimodal(builder)


def _parse_bool_env(name: str, default: bool = False) -> bool:
    raw = os.environ.get(name)
    if raw is None:
        return default
    return raw.strip().lower() in {"1", "true", "yes", "on"}


def create_app(
    gtfs_dir: Optional[str | Path] = None,
    data_dir: Optional[str | Path] = None,
    frontend_dir: Optional[str | Path] = None,
    enable_frontend: Optional[bool] = None,
    forecast_db_path: Optional[str | Path] = None,
    crosswalk_routes_path: Optional[str | Path] = None,
) -> FastAPI:
    resolved_gtfs_dir = Path(gtfs_dir or os.environ.get("TRANSITSYNC_GTFS_DIR") or DEFAULT_GTFS_DIR)
    resolved_data_dir = Path(data_dir or os.environ.get("TRANSITSYNC_DATA_DIR") or DEFAULT_DATA_DIR)
    resolved_frontend_dir = Path(
        frontend_dir or os.environ.get("TRANSITSYNC_FRONTEND_DIR") or FRONTEND_DIR
    )
    serve_frontend = (
        enable_frontend
        if enable_frontend is not None
        else _parse_bool_env("TRANSITSYNC_ENABLE_FRONTEND", default=False)
    )

    @asynccontextmanager
    async def lifespan(application: FastAPI):
        metro_service = RoutePlanningService(resolved_gtfs_dir)
        metro_ctx = metro_service.get_context()
        multimodal_service = _build_multimodal_service(resolved_gtfs_dir, resolved_data_dir)
        mm_ctx = multimodal_service.get_context()

        application.state.service = metro_service
        application.state.multimodal_service = multimodal_service
        application.state.connections = metro_ctx.connections
        application.state.stops = metro_ctx.stops
        application.state.evaluator = metro_ctx.evaluator
        application.state.multimodal_context = mm_ctx
        yield

    application = FastAPI(
        title="TransitSync Multi-Modal Smart Routing API",
        version="2.1.0",
        lifespan=lifespan,
    )
    configured_forecast_db = (
        forecast_db_path
        or os.environ.get("TRANSITSYNC_FORECAST_DB")
        or resolved_data_dir / "forecasts.sqlite3"
    )
    configured_crosswalk = (
        crosswalk_routes_path
        or os.environ.get("TRANSITSYNC_CROSSWALK_ROUTES")
        or resolved_data_dir / "crosswalk_routes.csv"
    )
    application.state.forecast_store = ForecastStore(
        configured_forecast_db,
        configured_crosswalk,
    )
    application.include_router(forecast_router)

    if serve_frontend and resolved_frontend_dir.is_dir():
        application.mount(
            "/static",
            StaticFiles(directory=str(resolved_frontend_dir)),
            name="static",
        )

    @application.get("/", include_in_schema=False)
    def root():
        if serve_frontend:
            index_path = resolved_frontend_dir / "index.html"
            if index_path.is_file():
                return FileResponse(str(index_path))
        return {
            "service": "TransitSync Multi-Modal Smart Routing API",
            "mode": "backend_only",
            "docs": "/docs",
            "health": "/health",
        }

    @application.get("/health", response_model=HealthResponse)
    def health() -> HealthResponse:
        metro_service: RoutePlanningService = application.state.service
        mm_service: RoutePlanningService = application.state.multimodal_service
        ctx = metro_service.get_context()
        mm_ctx = mm_service.get_context()
        summary = metro_service.calendar_summary
        mode_stats = mm_ctx.catalog.mode_stats if mm_ctx.catalog else {}
        return HealthResponse(
            status="ok",
            is_realtime=False,
            default_service_date=ctx.service_date,
            calendar_coverage={
                "start_date": summary.start_date,
                "end_date": summary.end_date,
                "feed_version": summary.feed_version,
                "publisher_name": summary.publisher_name,
            },
            stops_loaded=len(ctx.stops),
            connections_loaded=len(ctx.connections),
            multimodal_enabled=True,
            multimodal_modes=sorted(mode_stats.keys()),
            multimodal_stops_loaded=len(mm_ctx.stops),
            multimodal_connections_loaded=len(mm_ctx.connections),
            mode_breakdown=mode_stats,
        )

    @application.get("/modes")
    def list_modes(service_date: Optional[str] = Query(default=None)):
        mm_service: RoutePlanningService = application.state.multimodal_service
        try:
            ctx = mm_service.get_context(service_date=service_date)
        except ValueError as exc:
            raise HTTPException(status_code=422, detail=str(exc)) from exc
        catalog = ctx.catalog
        assert catalog is not None
        return {
            "status": "success",
            "service_date": ctx.service_date,
            "modes": catalog.mode_stats,
            "data_sources": {k: v.to_dict() for k, v in catalog.data_sources.items()},
            "interchanges_count": len(catalog.explicit_transfers),
        }

    @application.get("/stops")
    def list_stops(
        service_date: Optional[str] = Query(default=None),
        mode: Optional[str] = Query(default=None),
        multimodal: bool = Query(default=False),
        include_non_routable: bool = Query(default=False),
    ):
        if multimodal or mode is not None or include_non_routable:
            mm_service: RoutePlanningService = application.state.multimodal_service
            try:
                stations = mm_service.list_stations(
                    service_date=service_date,
                    mode=mode,
                    include_non_routable=include_non_routable,
                )
            except ValueError as exc:
                raise HTTPException(status_code=422, detail=str(exc)) from exc
            return {"status": "success", "count": len(stations), "data": stations}

        service: RoutePlanningService = application.state.service
        try:
            stations = service.list_stations(service_date=service_date)
        except ServiceDateError as exc:
            raise HTTPException(
                status_code=400,
                detail={
                    "error": "service_date_unavailable",
                    "message": str(exc),
                    "requested_date": exc.requested_date,
                    "available_start_date": exc.available_start_date,
                    "available_end_date": exc.available_end_date,
                },
            ) from exc
        return {"status": "success", "count": len(stations), "data": stations}

    def _should_use_multimodal(
        req: SearchRequest,
        metro_service: RoutePlanningService,
        mm_service: RoutePlanningService,
    ) -> bool:
        if req.multimodal or req.allowed_modes is not None:
            return True

        # Auto-promote to multi-modal if any requested stop/station belongs to a non-Metro mode
        metro_ctx = metro_service.get_context()
        mm_ctx = mm_service.get_context()
        assert mm_ctx.catalog is not None

        if req.origin_id and req.origin_id.strip() not in metro_ctx.stops:
            if req.origin_id.strip() in mm_ctx.catalog.stations:
                return True
        if req.destination_id and req.destination_id.strip() not in metro_ctx.stops:
            if req.destination_id.strip() in mm_ctx.catalog.stations:
                return True
        if req.origin_name and req.origin_name.strip():
            assert metro_ctx.parser is not None
            if not metro_ctx.parser.resolve_stop_ids_by_name(req.origin_name):
                if mm_ctx.catalog.resolve_stop_ids_by_name(
                    req.origin_name, include_non_routable=True
                ):
                    return True
        if req.destination_name and req.destination_name.strip():
            assert metro_ctx.parser is not None
            if not metro_ctx.parser.resolve_stop_ids_by_name(req.destination_name):
                if mm_ctx.catalog.resolve_stop_ids_by_name(
                    req.destination_name, include_non_routable=True
                ):
                    return True

        # Promote coordinate searches outside Metro L1/L2 walking range when multi-modal stops exist
        if req.origin_lat is not None and req.origin_lon is not None:
            if not find_nearby_stops(
                req.origin_lat, req.origin_lon, metro_ctx.stops, max_distance_m=req.max_walk_distance_m, max_results=1
            ) and find_nearby_stops(
                req.origin_lat, req.origin_lon, mm_ctx.stops, max_distance_m=req.max_walk_distance_m, max_results=1
            ):
                return True
        if req.destination_lat is not None and req.destination_lon is not None:
            if not find_nearby_stops(
                req.destination_lat, req.destination_lon, metro_ctx.stops, max_distance_m=req.max_walk_distance_m, max_results=1
            ) and find_nearby_stops(
                req.destination_lat, req.destination_lon, mm_ctx.stops, max_distance_m=req.max_walk_distance_m, max_results=1
            ):
                return True
        return False

    def _execute_search(req: SearchRequest, target_service: RoutePlanningService) -> SearchResponse:
        try:
            result = target_service.search_journeys(
                departure_time=req.departure_time,
                origin_id=req.origin_id,
                destination_id=req.destination_id,
                origin_name=req.origin_name,
                destination_name=req.destination_name,
                origin_lat=req.origin_lat,
                origin_lon=req.origin_lon,
                destination_lat=req.destination_lat,
                destination_lon=req.destination_lon,
                service_date=req.service_date,
                preference=req.preference,
                max_alternatives=req.max_alternatives,
                min_transfer_time_sec=req.min_transfer_time_sec,
                max_walk_distance_m=req.max_walk_distance_m,
                allowed_modes=set(req.allowed_modes) if req.allowed_modes is not None else None,
            )
        except LocationNotFoundError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc
        except ServiceDateError as exc:
            raise HTTPException(
                status_code=400,
                detail={
                    "error": "service_date_unavailable",
                    "message": str(exc),
                    "requested_date": exc.requested_date,
                    "available_start_date": exc.available_start_date,
                    "available_end_date": exc.available_end_date,
                },
            ) from exc
        except ValueError as exc:
            raise HTTPException(status_code=422, detail=str(exc)) from exc

        if not result["alternatives"]:
            raise HTTPException(
                status_code=404,
                detail="No feasible scheduled connections found.",
            )

        return SearchResponse(
            status="success",
            data=result["alternatives"],
            metadata=result["metadata"],
        )

    @application.post("/journeys/search", response_model=SearchResponse)
    def search_journey(req: SearchRequest) -> SearchResponse:
        metro_service: RoutePlanningService = application.state.service
        mm_service: RoutePlanningService = application.state.multimodal_service
        target = (
            mm_service
            if _should_use_multimodal(req, metro_service, mm_service)
            else metro_service
        )
        return _execute_search(req, target)

    @application.post("/multimodal/journeys/search", response_model=SearchResponse)
    def search_multimodal_journey(req: SearchRequest) -> SearchResponse:
        mm_service: RoutePlanningService = application.state.multimodal_service
        return _execute_search(req, mm_service)

    return application


app = create_app()
