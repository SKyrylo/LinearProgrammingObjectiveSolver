import argparse
from pathlib import Path
from importlib.util import spec_from_file_location, module_from_spec
from config_schema import ConfigSchema
from utils import ResourceAllocationModel


def main(config):
    model = ResourceAllocationModel()

    model.solve(
        num_resources=config.num_resources,
        num_products=config.num_products,
        profits=config.profits,
        resource_limits=config.resource_limits,
        consumption_matrix=config.consumption_matrix
    )

    model.print_result()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--config",
        help="Path to the config file",
        default="config.py"
    )
    args = parser.parse_args()

    config_path = Path(args.config)
    spec = spec_from_file_location("config", config_path)
    config_module = module_from_spec(spec)
    spec.loader.exec_module(config_module)

    if not hasattr(config_module, "get_config"):
        raise AttributeError(f"Config module must have 'get_config' function!")
    
    config = ConfigSchema(**config_module.get_config())

    main(config)
