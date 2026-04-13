I want to create an epic  "Visitor's Map Generator".  

The epic service will be used by event creators and visitors.

The service should be so simple, useful, direct and beautiful, that no one would ignore it.

# Map

The main aspect of the service is a printable map, occupying 2/3 of a page, with 2 extras sections that highligh event information and user health important aspects.

Layout 

- A4, landscape, margin
- 2/3 is a map
- 1/6 event information
- 1/6 visitor emergency health

The map:

- should be "user friendly" minimum mathematical poligon
- styles like an institucional playful invite
- main event location
- sidecar event locations
- restaurants
- pharmacy
- should not be cluttered
- people would attend event by foot, so consider at max 4 squares nearby.

# Event Creators

An event creator will access the page (with is a SPA), and:

- fill event basic details
- set the primary locations of event (which is the center of map)
- enable/disable auxiliary places (pharmacy,restaurant, .. nearby)
- enable/disable streets names

After that, they can share a link to visitor, with pre-filled event data  

The visitor, can fill their own important health details.  
After that, the visitors can go and print map

# Event

The information of event:

- Name, 
- Main Location, address
- Person Contact
- Phone/Email Contact
- QR ?

# Visitors

The visitor are from outside, so they don't know any place nearby.

They'll access access the page from an "shareable link" which is basically a pre-filled link data.

In it, they can complete their basic health information (which can be useful in case of emergency):

- medication
- allergies
- any special condition
- Emergency Contact

After that they will access the "preview" map and ask to print it.  

Notes

- It should be easy to read, 
- it needs to be usable by people with visual impairment or low acuity

Architecture Decisions

- The page should work without backend
- 

