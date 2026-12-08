Requirements (R):                   WHAT product or system needs to do to solve a problem
Specficiations (S):                 HOW it should be built to meet those needs
Domain Property/Assumptions (D):    Fact or assumption of environment which system operates on, independent to system
Relationships -- R are built around S and D. So assuming S and D, the requirements must be satisfied.

ex. 
1. “The train doors shall be closed whenever the train is moving.” -- R
2. “The train is moving if and only if its wheel-speed sensor reports a non-zero value.” -- D
3. “The door controller shall issue a door-close command whenever the wheel-speed
sensor reports a non-zero value.” -- R

Requirements Engineering (RE): Activity of development, elicitation, specification, analysis and management of stakeholder requirements