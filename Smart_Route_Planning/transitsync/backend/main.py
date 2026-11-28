"""FastAPI application exposing TransitSync's Smart Route Planning API."""

from __future__ import annotations

import os
from contextlib import asynccontextmanager
from pathlib import Path
from typing import Optional

from fastapi import FastAPI, HTTPException, Query

from transitsync.backend.schemas import HealthResponse, SearchRequest, SearchResponse
from transitsync.data_pipeline.schedule_manager import ServiceDateError
from transitsync.route_planning_service import LocationNotFoundError, RoutePlanningService

DEFAULT_GTFS_DIR = Path(__file__).resolve().parents[2] / "data" / "raw"


def create_app(gtfs_dir: Optional[str | Path] = None) -> FastAPI:
    resolved_dir = Path(gtfs_dir or os.environ.get("TRANSITSYNC_GTFS_DIR") or DEFAULT_GTFS_DIR)

    @asynccontextmanager
    async def lifespan(application: FastAPI):
        service = RoutePlanningService(resolved_dir)
        default_ctx = service.get_context()
        application.state.service = service
        application.state.connections = default_ctx.connections
        application.state.stops = default_ctx.stops
        application.state.evaluator = default_ctx.evaluator
        yield

    application = FastAPI(
        title="TransitSync Smart Routing API",
        version="2.0.0",
        lifespan=lifespan,
    )

    @application.get("/health", response_model=HealthResponse)
    def health() -> HealthResponse:
        service: RoutePlanningService = application.state.service
        ctx = service.get_context()
        summary = service.calendar_summary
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
        )

    @application.get("/stops")
    def list_stops(service_date: Optional[str] = Query(default=None)):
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

    @application.post("/journeys/search", response_model=SearchResponse)
    def search_journey(req: SearchRequest) -> SearchResponse:
        service: RoutePlanningService = application.state.service
        try:
            result = service.search_journeys(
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
                allowed_modes=set(req.allowed_modes) if req.allowed_modes else None,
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

    return application


app = create_app()
