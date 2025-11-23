from pydantic import BaseModel
from typing import List


class ConfigSchema(BaseModel):
    num_resources: int
    num_products: int
    profits: List[float]
    resource_limits: List[float]
    consumption_matrix: List[List[float]]
