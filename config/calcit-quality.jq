# Each budget lists [schema-dynamic max, unsafe-coerce max, allowed coverage].
def limits: {
  "memof.once/*frame-keyed-call-caches": [0, 0, "full"],
  "memof.once/*keyed-call-caches": [0, 0, "full"],
  "memof.once/*singleton-call-caches": [0, 0, "full"],
  "memof.once/clear-memof1-function!": [0, 0, "full"],
  "memof.once/memof1-as": [0, 0, "partial"],
  "memof.once/memof1-call-with-args": [0, 0, "full"]
};

.[0].data.definitions as $weak
| .[1].data.definitions as $coverage
| .[2].data.definitions as $dataDynamic
| limits as $limits
| ($weak | type == "array") and ($coverage | type == "array")
  and all($weak[];
    .id as $id
    | $limits[$id] as $limit
    | ($limit != null)
      and (
      .occurrences as $occurrences
      | ($occurrences | map(select(.kind == "schema-dynamic"))) as $sd
      | ($occurrences | map(select(.kind == "unsafe-coerce"))) as $uc
      | ($occurrences | map(select(.kind == "schema-open"))) as $open
      | ($occurrences | map(select(.kind != "schema-dynamic" and .kind != "unsafe-coerce" and .kind != "schema-open"))) as $other
      | ($other | length == 0)
        and ($sd | length <= $limit[0])
        and ($uc | length <= $limit[1])
        and ($open | length <= 1 and all(.[];
          if (["memof.once/*frame-keyed-call-caches", "memof.once/*keyed-call-caches", "memof.once/*singleton-call-caches"] | index($id)) != null then
            .intent == "intentional-open" and .detail == "schema-open:AnyFn:root:ref-item:list-item:type-arg:open=reflect"
          elif (["memof.once/clear-memof1-function!", "memof.once/memof1-call-with-args"] | index($id)) != null then
            .intent == "intentional-open" and .detail == "schema-open:AnyFn:arg:open=reflect"
          else false end))))
  and all($coverage[];
    .coverage == "full" or (.coverage == "partial" and $limits[.id][2] == "partial"))
  and ($dataDynamic | type == "array" and length == 0)
