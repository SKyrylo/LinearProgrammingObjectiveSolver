import pulp


class ResourceAllocationModel:
    def __init__(self):
        self.model = pulp.LpProblem("Integer_Resource_Allocation", pulp.LpMaximize)

        self.x = None

        self.m = None
        self.n = None
        self.c = None
        self.b = None
        self.A = None
    
    def solve(
            self,
            num_resources,
            num_products,
            profits,
            resource_limits,
            consumption_matrix
        ):
        self.m = num_resources
        self.n = num_products
        self.c = profits
        self.b = resource_limits
        self.A = consumption_matrix

        self.x = [pulp.LpVariable(f"x{j+1}", lowBound=0, cat="Integer") for j in range(self.n)] 

        self.model += pulp.lpSum([self.c[j] * self.x[j] for j in range(self.n)]), "Profit"

        for i in range(self.m):
            self.model += pulp.lpSum([self.A[i][j] * self.x[j] for j in range(self.n)]) <= self.b[i], f"Resource_{i+1}"

        self.model.solve()
    
    def print_result(self):
        if self.x is None:
            raise ValueError(f"Model has not been solved yet!")
        
        if pulp.LpStatus[self.model.status] == "Optimal":
            print(f"Optimal integer solution found.")
            solution = [int(self.x[i].varValue) for i in range(self.n)]

            print(f"===== Optimal production plan =====")
            for i in range(len(solution)):
                print(f"~ Produce {solution[i]} units of Product P{i+1}")
            
            max_profit = round(pulp.value(self.model.objective), 2)
            print(f"\nMaximum Profit (Z_max): {max_profit}")
        else:
            print(f"No optimal solution found. Status: {pulp.LpStatus[self.model.status]}")
