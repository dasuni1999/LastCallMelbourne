export type DealType = "table" | "happy_hour" | "special" | "other";

export type Venue = {
  id: string;
  name: string;
  suburb: string;
  address: string | null;
  slug: string | null;
};

export type DealRow = {
  id: string;
  venue_id: string;
  title: string;
  description: string | null;
  deal_type: DealType;
  starts_at: string;
  ends_at: string;
  status: string;
  image_url: string | null;
  venues: Venue | Venue[] | null;
};

export type Deal = Omit<DealRow, "venues"> & { venue: Venue | null };
