import { AppError } from "../utils/AppError";
import { haversineDistanceKm } from "../utils/geo";

const NEARBY_SEARCH_URL = "https://maps.googleapis.com/maps/api/place/nearbysearch/json";
const PHOTO_URL = "https://maps.googleapis.com/maps/api/place/photo";

interface GooglePlaceResult {
  place_id: string;
  name: string;
  vicinity?: string;
  formatted_address?: string;
  rating?: number;
  user_ratings_total?: number;
  geometry?: { location?: { lat: number; lng: number } };
  photos?: { photo_reference: string }[];
}

interface GooglePlacesResponse {
  status: string;
  error_message?: string;
  results: GooglePlaceResult[];
}

export interface PlaceSearchResult {
  placeId: string;
  name: string;
  address: string;
  rating: number | null;
  userRatingsTotal: number | null;
  location: { lat: number; lng: number } | null;
  distanceKm: number | null;
  photoUrl: string | null;
}

function getApiKey(): string {
  const key = process.env.GOOGLE_PLACES_API_KEY;
  if (!key) {
    throw new AppError("Google Places API key não configurada no servidor", 500);
  }
  return key;
}

export interface SearchPlacesInput {
  lat: number;
  lng: number;
  radiusKm: number;
  query?: string;
}

export async function searchPlaces(input: SearchPlacesInput): Promise<PlaceSearchResult[]> {
  const apiKey = getApiKey();

  const radiusMeters = Math.round(Math.max(input.radiusKm, 0.1) * 1000);
  const params = new URLSearchParams({
    location: `${input.lat},${input.lng}`,
    radius: String(radiusMeters),
    key: apiKey,
  });
  if (input.query) {
    params.set("keyword", input.query);
  }

  const response = await fetch(`${NEARBY_SEARCH_URL}?${params.toString()}`);
  const data = (await response.json()) as GooglePlacesResponse;

  if (data.status !== "OK" && data.status !== "ZERO_RESULTS") {
    throw new AppError(
      `Erro ao consultar Google Places: ${data.error_message ?? data.status}`,
      502
    );
  }

  return data.results.map((place) => {
    const location = place.geometry?.location ?? null;
    const distanceKm = location
      ? Math.round(haversineDistanceKm(input.lat, input.lng, location.lat, location.lng) * 10) / 10
      : null;
    const photoReference = place.photos?.[0]?.photo_reference;

    return {
      placeId: place.place_id,
      name: place.name,
      address: place.vicinity ?? place.formatted_address ?? "",
      rating: place.rating ?? null,
      userRatingsTotal: place.user_ratings_total ?? null,
      location,
      distanceKm,
      photoUrl: photoReference
        ? `/api/places/photo?ref=${encodeURIComponent(photoReference)}`
        : null,
    };
  });
}

export interface PlacePhoto {
  contentType: string;
  buffer: Buffer;
}

export async function fetchPlacePhoto(photoReference: string, maxWidth: number): Promise<PlacePhoto> {
  const apiKey = getApiKey();

  const params = new URLSearchParams({
    photoreference: photoReference,
    maxwidth: String(maxWidth),
    key: apiKey,
  });

  const response = await fetch(`${PHOTO_URL}?${params.toString()}`);
  if (!response.ok) {
    throw new AppError("Não foi possível carregar a foto do local", 502);
  }

  const arrayBuffer = await response.arrayBuffer();
  return {
    contentType: response.headers.get("content-type") ?? "image/jpeg",
    buffer: Buffer.from(arrayBuffer),
  };
}
