//                           _       _
// __      _____  __ ___   ___  __ _| |_ ___
// \ \ /\ / / _ \/ _` \ \ / / |/ _` | __/ _ \
//  \ V  V /  __/ (_| |\ V /| | (_| | ||  __/
//   \_/\_/ \___|\__,_| \_/ |_|\__,_|\__\___|
//
//  Copyright © 2016 - 2025 Weaviate B.V. All rights reserved.
//
//  CONTACT: hello@weaviate.io
//

package vectorizer

import (
	"context"

	"github.com/pkg/errors"
	"github.com/weaviate/weaviate/entities/moduletools"
	"github.com/weaviate/weaviate/modules/multi2vec-colpali/ent"
)

func (v *Vectorizer) Texts(ctx context.Context, inputs []string,
	cfg moduletools.ClassConfig,
) ([][]float32, error) {
	res, err := v.client.Vectorize(ctx, inputs, []string{}, v.getVectorizationConfig(cfg))
	if err != nil {
		return nil, errors.Wrap(err, "remote client vectorize")
	}
	if len(inputs) == 1 {
		// For single text input, return the multi-vector directly
		return res.TextVectors, nil
	}
	// For multiple inputs, this needs proper handling
	return nil, errors.New("multiple text inputs not yet supported for ColPali")
}

func (v *Vectorizer) getVectorizationConfig(cfg moduletools.ClassConfig) ent.VectorizationConfig {
	return ent.VectorizationConfig{InferenceURL: NewClassSettings(cfg).InferenceURL()}
}
