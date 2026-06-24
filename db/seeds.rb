# Seed the default Push / Pull / Legs plan.
#
# This file is idempotent: running `bin/rails db:seed` multiple times will not
# create duplicate templates or exercises. Templates are matched by name and
# exercises by name within their template.

PLAN = [
  {
    name: "Push",
    description: "Chest, shoulders and triceps.",
    exercises: [
      { name: "Incline Dumbbell Press", sets: 3, rep_min: 6,  rep_max: 10, minimum: true },
      { name: "Machine Chest Press or Flat Barbell Press", sets: 2, rep_min: 8,  rep_max: 10 },
      { name: "Seated Dumbbell Shoulder Press", sets: 2, rep_min: 8,  rep_max: 10 },
      { name: "Machine or Cable Chest Fly", sets: 2, rep_min: 12, rep_max: 15 },
      { name: "Lateral Raise", sets: 3, rep_min: 12, rep_max: 20, minimum: true },
      { name: "Cable Tricep Pushdown", sets: 2, rep_min: 10, rep_max: 15, minimum: true },
      { name: "Skullcrusher or Dips", sets: 2, rep_min: 10, rep_max: 12, optional: true }
    ]
  },
  {
    name: "Pull",
    description: "Back and biceps.",
    exercises: [
      { name: "Lat Pulldown or Assisted Pull-Up", sets: 3, rep_min: 6,  rep_max: 10, minimum: true },
      { name: "Machine Row or Dumbbell Row", sets: 3, rep_min: 8,  rep_max: 12, minimum: true },
      { name: "Straight-Arm Pulldown / Lat Prayer", sets: 2, rep_min: 12, rep_max: 15 },
      { name: "Rear Delt Fly", sets: 3, rep_min: 12, rep_max: 20 },
      { name: "EZ Bar Curl", sets: 2, rep_min: 8,  rep_max: 12, minimum: true },
      { name: "Hammer Curl or Dumbbell Curl", sets: 2, rep_min: 10, rep_max: 15 }
    ]
  },
  {
    name: "Legs + Abs",
    description: "Legs and abs.",
    exercises: [
      { name: "Leg Press", sets: 3, rep_min: 8,  rep_max: 12, minimum: true },
      { name: "Romanian Deadlift", sets: 3, rep_min: 8,  rep_max: 10, minimum: true },
      { name: "Leg Extension", sets: 2, rep_min: 10, rep_max: 15 },
      { name: "Seated Leg Curl", sets: 3, rep_min: 10, rep_max: 15 },
      { name: "Calf Raise", sets: 3, rep_min: 10, rep_max: 15 },
      { name: "Cable Crunch / Ab Machine / Crunch Machine", sets: 3, rep_min: 10, rep_max: 15, minimum: true },
      { name: "Walking Lunge", sets: 2, rep_min: 8, rep_max: 10, optional: true }
    ]
  }
]

PLAN.each_with_index do |workout, workout_index|
  template = WorkoutTemplate.find_or_initialize_by(name: workout[:name])
  template.position = workout_index + 1
  template.description = workout[:description]
  template.save!

  workout[:exercises].each_with_index do |exercise, exercise_index|
    record = template.exercise_templates.find_or_initialize_by(name: exercise[:name])
    record.position = exercise_index + 1
    record.target_sets = exercise[:sets]
    record.rep_min = exercise[:rep_min]
    record.rep_max = exercise[:rep_max]
    record.is_optional = exercise.fetch(:optional, false)
    record.is_minimum = exercise.fetch(:minimum, false)
    record.save!
  end
end

puts "Seeded #{WorkoutTemplate.count} workout templates and #{ExerciseTemplate.count} exercises."
