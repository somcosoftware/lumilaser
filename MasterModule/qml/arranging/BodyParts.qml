pragma Singleton
import QtQml

// The body parts that can be selected on the model (ids are BodyPartAreas.polygonName) and the
// muscles of each group.
QtObject {
  readonly property var parts: ({
      head: {
        label: "Head",
        group: "Head"
      },
      chest: {
        label: "Chest",
        group: "Chest"
      },
      leftArm: {
        label: "Left Arm",
        group: "Arm"
      },
      rightArm: {
        label: "Right Arm",
        group: "Arm"
      },
      leftHip: {
        label: "Left Hip",
        group: "Hip"
      },
      rightHip: {
        label: "Right Hip",
        group: "Hip"
      },
      leftCalf: {
        label: "Left Calf",
        group: "Calf"
      },
      rightCalf: {
        label: "Right Calf",
        group: "Calf"
      }
    })

  // `mark` is the muscle's label on the 3D model.
  readonly property var muscles: ({
      Head: [
        {
          name: "Frontalis",
          mark: "F"
        },
        {
          name: "Procerus",
          mark: "P"
        },
        {
          name: "Depressor supercilii",
          mark: "DS"
        },
        {
          name: "Orbicularis oculi",
          mark: "OOc"
        },
        {
          name: "Levator labii sup.",
          mark: "LIS"
        },
        {
          name: "Zygomaticus major",
          mark: "ZMJ"
        },
        {
          name: "Buccinator",
          mark: "BU"
        },
        {
          name: "Mentalis",
          mark: "Men"
        }
      ],
      Chest: [
        {
          name: "Pectoralis major",
          mark: "PM"
        },
        {
          name: "Rectus abdominis",
          mark: "RA"
        },
        {
          name: "External oblique",
          mark: "EO"
        }
      ],
      Arm: [
        {
          name: "Biceps",
          mark: "BB"
        },
        {
          name: "Brachialis",
          mark: "Br"
        },
        {
          name: "Pronator teres",
          mark: "PT"
        },
        {
          name: "Flexor radialis",
          mark: "FCR"
        },
        {
          name: "Palmaris longus",
          mark: "PL"
        },
        {
          name: "Flexor ulnaris",
          mark: "FCU"
        }
      ],
      Hip: [
        {
          name: "Rectus femoris",
          mark: "RF"
        },
        {
          name: "Vastus lateralis",
          mark: "VL"
        },
        {
          name: "Sartorius",
          mark: "S"
        },
        {
          name: "Iliacus",
          mark: "I"
        },
        {
          name: "Pectineus",
          mark: "Pe"
        }
      ],
      Calf: [
        {
          name: "Tibialis ant.",
          mark: "TA"
        },
        {
          name: "Tibialis post.",
          mark: "Ti"
        },
        {
          name: "Peroneus longus",
          mark: "PL"
        },
        {
          name: "Ext. digitorum",
          mark: "EDL"
        }
      ]
    })

  function label(bodyPart) {
    return parts[bodyPart]?.label ?? bodyPart;
  }

  function group(bodyPart) {
    return parts[bodyPart]?.group ?? bodyPart;
  }

  function musclesOf(bodyPart) {
    return muscles[group(bodyPart)] ?? muscles.Head;
  }
}
